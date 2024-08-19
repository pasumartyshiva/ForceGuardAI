/**
 * Trigger that handles various operations on Case object before and after insert/update events.
 */
trigger CaseTrigger on Case (before insert, before update, after insert, after update) {
    if (CaseTriggerHandler.hasRunOnce) return;
	
    // Define trigger context variables
    List<Case> newRecords = new List<Case>();
    List<Case> casesToSendToBilling = new List<Case>();
    List<Case> casesNotUpdatedByApi = new List<Case>();
    List<Case> caseUpdates = new List<Case>();
    Boolean isBeforeInsert = Trigger.isBefore && Trigger.isInsert;
    Boolean isBeforeUpdate = Trigger.isBefore && Trigger.isUpdate;
    Boolean isAfterInsert = Trigger.isAfter && Trigger.isInsert;
    Boolean isAfterUpdate = Trigger.isAfter && Trigger.isUpdate;
	public static Set<Id> groupUserIds = new Set<Id>();
    // Retrieve Integration User from Public Group
    //Environment_Variables__mdt objEV = Environment_Variables__mdt.getInstance('IntegrationUser');
	Group IntegrationPGroup = [SELECT Id FROM Group WHERE developername = 'Integration_Users' AND Type = 'Regular' LIMIT 1];
	if (IntegrationPGroup != null) {
            // Get the list of User Ids in the Public Group
            List<GroupMember> groupMembers = [SELECT UserOrGroupId FROM GroupMember WHERE GroupId = :IntegrationPGroup.Id];
            

            for (GroupMember gm : groupMembers) {
                groupUserIds.add(gm.UserOrGroupId);
            }
    }
    // Logic for handling Case records based on trigger context
    if (isBeforeUpdate || isAfterInsert) {
        
        for (Case newCase : Trigger.new) {
             if (!groupUserIds.contains(newCase.LastModifiedById)) {
                 casesNotUpdatedByApi.add(newCase);
             }
            if(Trigger.oldMap!=null){
                Case oldCase = Trigger.oldMap.get(newCase.Id);
            }
            
           
        }
    }

    if (isAfterUpdate) {
        for (Case newCase : Trigger.new) {
            Case oldCase = Trigger.oldMap.get(newCase.Id);
            Boolean changedEndUseDate = oldCase.End_of_Use_Date__c != newCase.End_of_Use_Date__c;

            if (newCase.End_of_Use_Date__c != null && changedEndUseDate) {
                newRecords.add(newCase);
            }

            if (newCase.NPI__c != null && oldCase.NPI__c != newCase.NPI__c) {
                caseUpdates.add(newCase);
            }

            Boolean isSetToBilling = newCase.Send_to_Billing__c && !oldCase.Send_to_Billing__c;
            Boolean isChangedStatusToCancelled = oldCase.Status != newCase.Status && newCase.Status == 'Cancelled';
            Boolean isChangedStatusFromCancelled = oldCase.Status != newCase.Status && oldCase.Status == 'Cancelled';

            if (isChangedStatusFromCancelled) {
                
            }

            if (isSetToBilling || isChangedStatusToCancelled) {
                casesToSendToBilling.add(newCase);
            }
        }

        if (casesToSendToBilling.size() > 0) {
            BrightreeBillingHelper BTHelperInit = new BrightreeBillingHelper();
            BTHelperInit.BuildAndPublishSendToBilling(Trigger.new, Trigger.oldMap);
        }

        if (newRecords.size() > 0) {
            platformEventsTriggerHelper.captureEOUChanges('Case', newRecords, Trigger.oldMap);
        }

        if (caseUpdates.size() > 0) {
            BrightreeBillingHelper.captureCasePrescriberChanges(caseUpdates, Trigger.oldMap);
        }

        CaseTriggerHandler.sendATDEvent(Trigger.new, Trigger.oldMap);
        BrightreeBillingHelper_ReOrder.onAfterUpdate(Trigger.new, Trigger.oldMap);
        CaseCdxEventsTriggerHandler.onAfterUpdate(Trigger.new, Trigger.oldMap);
    }

    if (isAfterInsert) {
        if (casesNotUpdatedByApi.size() > 0) {
            platformEventsTriggerHelper.captureAndPublishChangesonInsert('Case', casesNotUpdatedByApi);
        }
        CaseTriggerHandler.updateOrderPriority(Trigger.new);
    }

    if (isBeforeUpdate) {
        if (casesNotUpdatedByApi.size() > 0) {
            caseTriggerHelper.updateWIPBasedOnDestinationAndStatus(casesNotUpdatedByApi, Trigger.oldMap);
        }
        ProblemCodeService.setComplaintStatusOnCaseRecordTypeChange(Trigger.new, Trigger.oldMap);
        ProblemCodeService.validateComplaintStatusChange(Trigger.new, Trigger.oldMap);
    }

    if (isBeforeInsert || isBeforeUpdate) {
        AccountExtFieldsSyncer.onBeforeCaseInsertUpdate(Trigger.new, Trigger.oldMap);
        CaseTriggerHandler.ownerAutomations(Trigger.new, Trigger.oldMap);
    }

    if (Trigger.isAfter) CaseTriggerHandler.hasRunOnce = true;
}
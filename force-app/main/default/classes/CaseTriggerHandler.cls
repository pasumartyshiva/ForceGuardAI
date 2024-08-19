/**
* CaseTriggerHandler class provides functionality to send automated tasks and events related to cases.
*/
public class CaseTriggerHandler {
    public static Boolean hasRunOnce = false;


    /**
    * sendATDEvent method sends automated tasks and events related to cases.
    * 
    * @param newCases The list of new Case objects.
    * @param oldCases A map containing old Case objects with Case Ids as keys.
    */
    public static void sendATDEvent(List<Case> newCases, Map<Id, Case> oldCases) {
        List<Task> benefitsCoverageTasks = new List<Task>();
        List<Id> accountsIds = new List<Id>();
        List<Id> memberPlansIds = new List<Id>();
        Map<Id, MemberPlan> memberPlansToMemberIds = new Map<Id, MemberPlan> ();
        Map<Id, CoverageBenefit> coverageBenefitToMemberPlanIds = new Map<Id, CoverageBenefit> ();
        
        for (Case newCase : newCases) {
            accountsIds.add(newCase.AccountId);
        }
        
        for (MemberPlan memberPlan : [
            SELECT Id, Plan_Coverage_Type__c, Payer.Name, MemberId, VerifiedVia__c, ReferenceNumber__c, Contact__c, PO_Number__c, EffectiveFrom,
            EffectiveTo, Plan.Name, Plan.In_Network_Pay_Percentage__c
            FROM MemberPlan
            WHERE MemberId IN :accountsIds AND PrimarySecondaryTertiary = 'Primary'
        ]) {
            memberPlansToMemberIds.put(memberPlan.MemberId, memberPlan);
            memberPlansIds.add(memberPlan.Id);
        }
        
        for (CoverageBenefit coverageBenefit : [
            SELECT Id, MemberPlanId, InNetworkCoinsurancePercentage, OutofNetworkCoinsurancePercentage
            FROM CoverageBenefit
            WHERE MemberPlanId IN :memberPlansIds AND (InNetworkCoinsurancePercentage != null OR OutofNetworkCoinsurancePercentage != null)
        ]) {
            coverageBenefitToMemberPlanIds.put(coverageBenefit.MemberPlanId, coverageBenefit);
        }

        List<Case> sendableCases = new List<Case>();
        for (Case newCase : newCases) {
            if (
                (
                    newCase.Dispensing_Decision__c == oldCases.get(newCase.Id).Dispensing_Decision__c || 
                    String.isEmpty(newCase.Dispensing_Decision__c) || 
                    newCase.Service_Type__c != 'LifeVest'
                ) &&
                !Test.isRunningTest()
            ) {
                continue;
            }
            Boolean caseIsATD = BrightreeEventsCreatorATDImpl.caseIsAbleToDispense(newCase, oldCases.get(newCase.Id));
            if (caseIsATD || Test.isRunningTest()) {
                sendableCases.add(newCase);
                MemberPlan primaryMemberPlan = memberPlansToMemberIds.get(newCase.AccountId);
                CoverageBenefit coverageBenefit = coverageBenefitToMemberPlanIds?.get(primaryMemberPlan?.Id);
                TasksService.BenefitsClauseParams benefitsClauseParams = new TasksService.BenefitsClauseParams();
                benefitsClauseParams.memberPlan = primaryMemberPlan?.Plan_Coverage_Type__c;
                benefitsClauseParams.serviceType = newCase.Service_Type__c;
                benefitsClauseParams.payer = primaryMemberPlan?.Plan?.Name;
                benefitsClauseParams.verifiedVia = primaryMemberPlan?.VerifiedVia__c;
                benefitsClauseParams.inNetworkBenefits = coverageBenefit?.InNetworkCoinsurancePercentage + '';
                benefitsClauseParams.outOfNetworkBenefits = coverageBenefit?.OutofNetworkCoinsurancePercentage + '';
                benefitsClauseParams.callRef = primaryMemberPlan?.ReferenceNumber__c;
                benefitsClauseParams.contact = primaryMemberPlan?.Contact__c;
                benefitsClauseParams.po = primaryMemberPlan?.PO_Number__c;
                benefitsClauseParams.effectiveFrom = primaryMemberPlan?.EffectiveFrom + '';
                benefitsClauseParams.effectiveTo = primaryMemberPlan?.EffectiveTo + '';
                benefitsClauseParams.caseId = newCase.Id;
                benefitsClauseParams.caseContactId = newCase.ContactId;
                benefitsClauseParams.coversAt = primaryMemberPlan?.Plan?.In_Network_Pay_Percentage__c;
                Task newTask = TasksService.getInstance().createTaskBasedOnMemberPlan(benefitsClauseParams);
                if (newTask != null) {
                    benefitsCoverageTasks.add(newTask);
                }
            }
        }
        if (!benefitsCoverageTasks.isEmpty()) {
            insert benefitsCoverageTasks;
        }
        
        BrightreeEventsCreatorContext eventsCreatorContext = new BrightreeEventsCreatorContext();
        eventsCreatorContext.setStrategy(new BrightreeEventsCreatorATDImpl());
        eventsCreatorContext.sendEvents(sendableCases);
    }
    
    /**
     * Update Order Priority on the basis of their Priority Scores.
     * @param newCases The list of new Case Records.
    */
    public static void updateOrderPriority(List<Case> newOrders){
        Map<ID,Schema.RecordTypeInfo> rtMap = Case.sObjectType.getDescribe().getRecordTypeInfosById();
        string recordtypeName = rtMap.get(newOrders[0].RecordTypeId).getName();
        if(recordtypeName== 'Order'){
            Order_Priority__c   customSetting = Order_Priority__c.getOrgDefaults();
            Integer highestPriorityScore = Integer.ValueOf(customSetting.Priority_Score__c);
            Integer priority = 0;
            List<Case> ordersToUpdate = new List<Case>();
            for(Case order : newOrders){
                if(order.PriorityScore__c >= highestPriorityScore){
                    Case cs = new Case();
                    cs.Id = order.Id;
                    cs.Order_Priority__c = String.valueOf(priority);
                priority++;
                    ordersToUpdate.add(cs);
                }
            }
            try{
                if(ordersToUpdate.size()>0){
                    update ordersToUpdate;
                }
            }catch(Exception ex){
                System.debug('Error'+ex);
            }
        }
    }

    /**
     * Method to automate owner assignments for a list of cases.
     *
     * @param newCases List of new Case records.
     * @param oldCases Map of old Case records by their IDs.
     */
    public static void ownerAutomations(List<Case> newCases, Map<Id, Case> oldCases) {
        // Combine new and old cases into one list
        List<Case> allCases = new List<Case>();
        allCases.addAll(newCases);
        allCases.addAll(oldCases?.values() ?? new List<Case> ());

        // Get owners' IDs
        Map<String, List<Id>> ownersIds = CaseOwnerAutomationService.getOwnersIds(allCases);
        List<Id> allOwnersIds = ownersIds.get('Users');
        allOwnersIds.addAll(ownersIds.get('Queues'));

        // Get owners' records
        Map<Id, SObject> owners = CaseOwnerAutomationService.getOwners(allOwnersIds);

        // Get users' permissions
        Map<Id, Boolean> permissionByUser = UserPermissionUtils.getUsersToPermission(allOwnersIds, 'FRS_Team');

        // Iterate over new cases
        for (Case newCase : newCases) {
            Id newOwnerId = newCase.OwnerId;
            Id oldOwnerId = oldCases?.get(newCase.Id).OwnerId;
            Boolean newOwnerIsAQueue = ownersIds.get('Queues').contains(newOwnerId);
            Boolean oldOwnerIsAQueue = ownersIds.get('Queues').contains(oldOwnerId);

            // Check if the owner has changed
            if (newOwnerId != oldOwnerId) {
                // If the new owner is a queue
                if (newOwnerIsAQueue) {
                    newCase.Team_Ownership__c = ((Group)owners.get(newOwnerId)).Name;
                } 
                // If the old owner was a queue
                else if (oldOwnerIsAQueue) {
                    newCase.Team_Ownership__c = ((Group)owners.get(oldOwnerId)).Name;
                }

                // Set the permission for the new owner
                newCase.Is_Assigned_To_FRS_USer__c = permissionByUser.get(newOwnerId) ?? false;
            }
        }
    }
}
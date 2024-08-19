/**
 * BrightreeEventsCreatorTasksImpl class implements the IBrightreeEventsCreator interface
 * and is responsible for preparing events based on a list of Task objects.
 */
public class BrightreeEventsCreatorTasksImpl implements IBrightreeEventsCreator {

    private String eventType = 'Insert';

    /**
     * Constructor for BrightreeEventsCreatorTasksImpl class.
     * 
     * @param eventType The type of event.
     */
    public BrightreeEventsCreatorTasksImpl(String eventType) {
        this.eventType = eventType;
    }
    
    /**
     * prepareEvents method prepares SalesforceUpdates__e events based on the provided list of Task objects.
     * 
     * @param tasks The list of Task objects to process.
     * @return A list of SalesforceUpdates__e events.
     */
    public List<SalesforceUpdates__e> prepareEvents(List<Task> tasks) {
        Set<Id> newTasksContactsIds = new Set<Id>();
        Set<Id> newTasksCasesIds = new Set<Id>();
        Set<Id> newTasksBrightreeNotesIds = new Set<Id>();

        List<Task> sendableTasks = new List<Task>();

        for (Task task : tasks) {
            if (taskIsSendable(task)) {
                sendableTasks.add(task);
                newTasksContactsIds.add(task.WhoId);
                newTasksBrightreeNotesIds.add(task.Brightree_Notes_Jn__c);
                String whatIdSObjectType = task.WhatId?.getSObjectType().getDescribe().getName();
                if (whatIdSObjectType == 'Case') {
                    newTasksCasesIds.add(task.WhatId);
                }
            }
        }

        if (sendableTasks.size() == 0) {
            return new List<SalesforceUpdates__e>();
        }

        Map<Id, Account> relatedAccounts = new Map<Id, Account>();
        for (Account relatedAccount : [
            SELECT Id, HNumber__c, MNumber__c, SNumber__c, ZNumber__c, BrightreePTKey__c, BrightreePTKeyLV__c, PersonContactId
            FROM Account 
            WHERE PersonContactId IN :newTasksContactsIds AND PersonContactId != null
        ]) {
            relatedAccounts.put(relatedAccount.PersonContactId, relatedAccount);
        }

        Map<Id, Case> relatedCases = new Map<Id, Case>([
            SELECT Id, CaseNumber, Service_Type__c, Send_to_Billing__c, BrightreeSalesOrderID__c, Dispensing_Decision__c,
                (SELECT Id, Authorization_Reference_Number__c FROM Care_Preauths__r ORDER BY CreatedDate DESC LIMIT 1)
            FROM Case 
            WHERE Id In :newTasksCasesIds
        ]);
		Map<String, String> btPTKeyMap;
        Account relatedAccount = new Account();
        Case relatedCase = new Case();

        List<Brightree_Comments__c> relatedComments = [
            SELECT Brightree_Notes_Jn__c, Comments__c  
            FROM Brightree_Comments__c 
            WHERE Brightree_Notes_Jn__c In :newTasksBrightreeNotesIds AND Brightree_Notes_Jn__c != null
        ];

        Map<Id, String> commentToBTJnId = new Map<Id, String>();
        for (Brightree_Comments__c relatedComment : relatedComments) {
            commentToBTJnId.put(relatedComment.Brightree_Notes_Jn__c, relatedComment.Comments__c);
        }

        Map<String, TaskTypeMapping> mappings;
        Map<String, Object> sendingTask;

        List<SalesforceUpdates__e> publishingEvents = new List<SalesforceUpdates__e>();
        for (Task task : tasks) {

            relatedCase = relatedCases.get(task.WhatId);
            if (relatedCase == null) {
                continue;
            }
            relatedAccount = relatedAccounts.get(task.WhoId);
            if (relatedAccount != null) {
                if (!taskIsSendable(relatedAccount, relatedCase)) {
                    continue;
                }
                List<CarePreauth> carePreauths = relatedCase.Care_Preauths__r;
                CarePreauth carePreauth;
                if (!carePreauths.isEmpty()) {
                    carePreauth = carePreauths.get(0);
                }
                btPTKeyMap = buildBTPTKeyMap(task, relatedAccount, relatedCase, carePreauth);
            }

            String eventType = JSON.serialize(relatedCase.Service_Type__c).contains('LifeVest') ?
                'Send Note to BT for Lifevest ' + eventType:
                'Send Note to BT for CDx ' + eventType;
            String relatedRecordDetails = buildRelatedRecordDetails(relatedCase);
            
            mappings = TaskTypeMapping.getMappings(relatedCase?.Service_Type__c);

            sendingTask = TasksService.taskWithEnumsAsMap(task, relatedCase?.Service_Type__c);
            sendingTask.put('Type', mappings.get(task.Type)?.type);
            sendingTask.put('Task_Type__c', mappings.get(task.Type)?.taskType);

            SalesforceUpdates__e event = new SalesforceUpdates__e();
            event.External_Ids__c = JSON.serialize(btPTKeyMap);
            event.RecordId__c = task.Id;
            event.Event_Type__c = eventType;
            event.RecordTypeId__c = String.valueOf(task.RecordTypeId);
            event.Object_Type__c = 'Task';
            event.ChildRecords__c = 'Assigned To: ' + task.Activity_Owner__c + ', "UserId: ' + task.OwnerId + '"';
            event.RelatedRecordDetails__c = relatedRecordDetails;
            event.BT_Notes__c = JSON.serialize(sendingTask);
            event.Brightree_Comments__c = commentToBTJnId.get(task.Brightree_Notes_Jn__c);

            publishingEvents.add(event);
        }
        
        return publishingEvents;
    }

    /**
     * buildBTPTKeyMap method constructs the Brightree PT key map for a Task object.
     * 
     * @param task The Task object.
     * @param relatedAccount The related Account object.
     * @param relatedCase The related Case object.
     * @param relatedCareAuth The related CarePreauth object.
     * @return A map containing the Brightree PT key values.
     */
    private Map<String, String> buildBTPTKeyMap(Task task, Account relatedAccount, Case relatedCase, CarePreauth relatedCareAuth) {
        Map<String, String> btPTKeyMap = new Map<String, String>();
        btPTKeyMap.put('HNumber__c', relatedAccount.HNumber__c);
        btPTKeyMap.put('MNumber__c', relatedAccount.MNumber__c);
        btPTKeyMap.put('SNumber__c', relatedAccount.SNumber__c);
        btPTKeyMap.put('ZNumber__c', relatedAccount.ZNumber__c);
        btPTKeyMap.put('BrightreeNoteKey__c', task.BrightreeNoteKey__c);
        btPTKeyMap.put('BrightreePTKey__c', relatedAccount.BrightreePTKey__c);
        btPTKeyMap.put('BrightreePTKeyLV__c', relatedAccount.BrightreePTKeyLV__c);
        btPTKeyMap.put('BrightreeSalesOrderID__c', relatedCase.BrightreeSalesOrderID__c);
        btPTKeyMap.put('Authorization_Reference_Number__c', relatedCareAuth?.Authorization_Reference_Number__c);
        return btPTKeyMap;
    }

    /**
     * buildRelatedRecordDetails method constructs the related record details string for a Case object.
     * 
     * @param relatedCase The related Case object.
     * @return A string containing the related record details.
     */
    private String buildRelatedRecordDetails(Case relatedCase) {
        if (relatedCase != null) {
            return String.join(
                new List<String> {
                    '"Case"',
                    '"CaseId: ' + relatedCase.Id +'"',
                    '"CaseNumber: ' + relatedCase.CaseNumber +'"'
                }, ', '
            );
        } 
        return null;
    }

    /**
     * taskIsSendable method checks if a Task is sendable based on the related Account.
     * 
     * @param relatedAccount The related Account object.
     * @return True if the Task is sendable, otherwise false.
     */
    private Boolean taskIsSendable(Account realtedAccount, Case relatedCase) {
        Boolean accountHasBrightreePTKey = String.isNotBlank(realtedAccount?.BrightreePTKey__c);
        Boolean accountHasBrightreePTKeyLV = String.isNotBlank(realtedAccount?.BrightreePTKeyLV__c);
        Boolean relatedCaseIsDenied = relatedCase.Dispensing_Decision__c == 'Dispensing Denied';
        
        return (accountHasBrightreePTKey || accountHasBrightreePTKeyLV) && !relatedCaseIsDenied;
    }

    private Boolean taskIsSendable(Task task) {
        String reimbursementLVRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Reimbursement_LV').getRecordTypeId();
        String reimbursementTaskRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Reimbursement_Tasks').getRecordTypeId();

        Boolean insertedTaskIsSendable = eventType == 'Insert' &&
            (task.RecordTypeId == reimbursementLVRecordTypeId || task.RecordTypeId == reimbursementTaskRecordTypeId);
        Boolean updatedTaskIsSendable = eventType == 'Update' && String.isNotBlank(task.BrightreeNoteKey__c);

        return insertedTaskIsSendable || updatedTaskIsSendable;
    }
    
}
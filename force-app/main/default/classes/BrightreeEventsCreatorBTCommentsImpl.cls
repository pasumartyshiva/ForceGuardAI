/**
 * BrightreeEventsCreatorBTCommentsImpl class is responsible for preparing Salesforce event records
 * based on incoming Brightree Comments records. It extracts relevant information from associated
 * records and constructs custom events for publishing.
 */
public class BrightreeEventsCreatorBTCommentsImpl implements IBrightreeEventsCreator {
    
    /**
     * prepareEvents method prepares SalesforceUpdates__e events based on incoming Brightree Comments records.
     * It extracts relevant information from associated records and constructs custom events for publishing.
     * 
     * @param btComments List of Brightree Comments records for which events need to be prepared.
     * @return List of SalesforceUpdates__e events prepared for publishing.
     */
    public List<SalesforceUpdates__e> prepareEvents(List<Brightree_Comments__c> btComments) {
        Set<Id> btNotesIds = new Set<Id>();
        Set<Id> tasksIds = new Set<Id>();
        Set<Id> casesIds = new Set<Id>();
        Set<Id> creatorsIds = new Set<Id>();
        Set<Id> newTasksContactsIds = new Set<Id>();

        for (Brightree_Comments__c btComment : btComments) {
            btNotesIds.add(btComment.Brightree_Notes_Jn__c);
            creatorsIds.add(btComment.CreatedById);
        }

        Map<Id, Brightree_Notes_Jn__c> btNotesToIds = new Map<Id, Brightree_Notes_Jn__c>([
            SELECT Task_Id__c
            FROM Brightree_Notes_Jn__c
            WHERE Id IN :btNotesIds
        ]);
        for (Brightree_Notes_Jn__c btNote : btNotesToIds.values()) {
            tasksIds.add(btNote.Task_Id__c);
        }

        Map<Id, Task> tasksToIds = new Map<Id, Task>([
            SELECT LastModifiedDate, Task_Detail_Link__c, WhatId, AccountId, WhatCount, Assigned_To__c, Activity_Owner__c, Brightree_Notes_Jn__c, 
                IsHighPriority, IsClosed, WhoCount, OwnerId, CreatedById, RecordTypeId, FSL__Count_of_Events__c, AMS_Value_Deck__c, IsReminderSet, 
                CoPA_Button_Visibility__c, State__c, Status, IsDeleted, FSL__Count_of_Tasks__c, WhoId, Created_Date_2__c, IsVisibleInSelfService, Priority, 
                HealthCloudGA__TaskType__c, Territory_Manager__c, IsRecurrence, Primary_Activity__c, Target_Type__c, Subject, SystemModstamp, 
                Territory_Code__c, IsArchived, HFMS_Value_Deck__c, Type, Submit_for_Approval__c, Task_Subject__c, TaskSubtype, Running_User__c, CreatedDate, 
                Id, LastModifiedById, BrightreeNoteKey__c, Account.BrightreePTKey__c, Account.BrightreePTKeyLV__c
            FROM Task
            WHERE Id IN :tasksIds
        ]);
        for (Task task : tasksToIds.values()) {
            newTasksContactsIds.add(task.WhoId);
            casesIds.add(task.WhatId);
        }

        Map<Id, Case> casesToIds = new Map<Id, Case>([
            SELECT Service_Type__c, BrightreeSalesOrderID__c, Dispensing_Decision__c
            FROM Case
            WHERE Id IN :casesIds
        ]);

        Map<Id, User> usersToIds = new Map<Id, User>([
            SELECT Name
            FROM User
            WHERE Id IN :creatorsIds
        ]);

        Map<Id, Account> relatedAccounts = new Map<Id, Account>();
        for (Account relatedAccount : [
            SELECT Id, HNumber__c, MNumber__c, SNumber__c, ZNumber__c, BrightreePTKey__c, BrightreePTKeyLV__c, PersonContactId
            FROM Account 
            WHERE PersonContactId IN :newTasksContactsIds
        ]) {
            relatedAccounts.put(relatedAccount.PersonContactId, relatedAccount);
        }

        List<SalesforceUpdates__e> publishingEvents = new List<SalesforceUpdates__e>();
        for (Brightree_Comments__c btComment : btComments) {

            Brightree_Notes_Jn__c relatedNote = btNotesToIds.get(btComment.Brightree_Notes_Jn__c);
            Task relatedTask = tasksToIds.get(relatedNote.Task_Id__c);
            Account relatedAccount = relatedAccounts.get(relatedTask.WhoId);
            Case relatedCase = casesToIds.get(relatedTask.WhatId);
            if (relatedTask == null || !taskIsSendable(relatedAccount, relatedCase)) {
                continue;
            }

            String eventType = 'CDx';
            if (relatedCase.Service_Type__c == 'LifeVest') {
                eventType = 'LifeVest';
            }

            Map<String, Object> sendingComment = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(btComment));
            sendingComment.put('CreatedByName', usersToIds.get(btComment.CreatedById)?.Name);

            Map<String, TaskTypeMapping> mappings = TaskTypeMapping.getMappings(relatedCase?.Service_Type__c);
            Map<String, Object> sendingTask = TasksService.taskWithEnumsAsMap(relatedTask, relatedCase?.Service_Type__c);
            sendingTask.put('Type', mappings.get(relatedTask.Type)?.type);
            sendingTask.put('Task_Type__c', mappings.get(relatedTask.Type)?.taskType);

            SalesforceUpdates__e event = new SalesforceUpdates__e();
            event.RecordId__c = btComment.Id;
            event.Event_Type__c = eventType + ' Brightree comment insert';
            event.Object_Type__c = 'Brightree_Comments__c';
            event.RelatedRecordDetails__c = buildRelatedRecordDetails(relatedNote);
            event.BT_Notes__c = JSON.serialize(sendingTask);
            event.Brightree_Comments__c = btComment.Comments__c;
            event.ChangedFields__c = JSON.serialize(sendingComment);
            event.External_Ids__c = buildExternalIds(relatedTask, relatedCase, relatedAccount);

            publishingEvents.add(event);
        }     
        
        return publishingEvents;
    }

    /**
     * buildRelatedRecordDetails method constructs related record details for a given Brightree Notes Junction record.
     * 
     * @param relatedNote The Brightree Notes Junction record for which related record details need to be constructed.
     * @return String containing related record details.
     */
    private static String buildRelatedRecordDetails(Brightree_Notes_Jn__c relatedNote) {
        if (relatedNote != null) {
            return String.join(
                new List<String> {
                    '"Brightree_Notes_Jn__c"',
                    '"Brightree_Notes_Jn__c: ' + relatedNote.Id +'"'
                }, ', '
            );
        } 
        return null;
    }

    /**
     * buildExternalIds method constructs external IDs for a given Task and Case record.
     * 
     * @param task The Task record for which external IDs need to be constructed.
     * @param relatedCase The Case record associated with the Task.
     * @return String containing external IDs in JSON format.
     */
    private static String buildExternalIds(Task task, Case relatedCase, Account relatedAccount) {
        Map<String, String> result = new Map<String, String>();
        result.put('BrightreeNoteKey__c', task.BrightreeNoteKey__c);
        result.put('BrightreePTKey__c', relatedAccount?.BrightreePTKey__c);
        result.put('BrightreePTKeyLV__c', relatedAccount?.BrightreePTKeyLV__c);
        result.put('BrightreeSalesOrderID__c', relatedCase?.BrightreeSalesOrderID__c);
        
        return JSON.serialize(result);
    }

    private static Boolean taskIsSendable(Account realtedAccount, Case relatedCase) {
        Boolean accountHasBrightreePTKey = String.isNotBlank(realtedAccount?.BrightreePTKey__c);
        Boolean accountHasBrightreePTKeyLV = String.isNotBlank(realtedAccount?.BrightreePTKeyLV__c);
        Boolean relatedCaseIsDenied = relatedCase.Dispensing_Decision__c == 'Dispensing Denied';
        
        return (accountHasBrightreePTKey || accountHasBrightreePTKeyLV) && !relatedCaseIsDenied;
    }

}
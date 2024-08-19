/**
 * NewBTNoteController class provides methods for handling operations related to Brightree notes in the Salesforce Lightning component context.
 */
public with sharing class NewBTNoteController {
    
    /**
     * getRecordTypeIdByCaseServiceType method retrieves the appropriate record type Id based on the service type of the case.
     * 
     * @param caseId The Id of the Case record.
     * @return The Id of the appropriate record type for Task based on the service type of the case.
     */
    @AuraEnabled(cacheable=true)
    public static string getRecordTypeIdByCaseServiceType(Id caseId){
        Case relatedCase = [SELECT Id, Service_Type__c  FROM Case WHERE Id = :caseId];
        if (relatedCase.Service_Type__c == 'LifeVest') {
            return Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Reimbursement_LV').getRecordTypeId();
        } 
        return Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Reimbursement_Tasks').getRecordTypeId();
    }

    /**
     * getDefaultDate method retrieves the default date for a Task based on the task type and case service type.
     * 
     * @param taskType The type of the Task.
     * @param caseId The Id of the Case record.
     * @return The default date for the Task based on the task type and case service type.
     */
    @AuraEnabled(cacheable=true)
    public static Date getDefaultDate(String taskType, String caseId){
        String serviceType = getCaseInfo(caseId).Service_Type__c;
        String query = 'SELECT Date_Interval__c FROM ';
        if (serviceType == 'LifeVest') {
            query += 'Task_Type_Mapping_LV__mdt ';
            
        } else {
            query += 'Task_Type_Mapping__mdt ';
        }
        query += 'WHERE Label = :taskType AND Date_Interval__c != null';
        List<SObject> result = Database.query(query);
        if (!result.isEmpty()) {
            return System.today().addDays(((Decimal)result.get(0).get('Date_Interval__c')).intValue());
        }
        return null;
    }

    /**
     * getCaseInfo method retrieves information about a Case record.
     * 
     * @param caseId The Id of the Case record.
     * @return The Case record containing information such as Id, related contact Id, and service type.
     */
    @AuraEnabled(cacheable=true)
    public static Case getCaseInfo(Id caseId){
        Case relatedCase = [SELECT Id, Account.PersonContactId, Service_Type__c  FROM Case WHERE Id = :caseId];
        return relatedCase;
    }

    /**
     * upsertTask method upserts a Task record.
     * 
     * @param task The Task record to upsert.
     * @return The upserted Task record.
     */
    @AuraEnabled
    public static Task upsertTask(Task task){
        upsert task;
        return task;
    }
}
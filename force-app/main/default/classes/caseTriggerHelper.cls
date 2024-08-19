public without sharing class caseTriggerHelper {
    
    public static void captureAndPublishChanges(List<Case> newCase, Map<Id, Case> oldCaseMap) {
        List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
        Case oldCase;
        Map<String, Object> changedFields = new Map<String, Object>();
        Map<String, Object> externalFields = new Map<String, Object>();
        for (Case updatedCase : newCase) {
            if(oldCaseMap!=null){
                oldCase = oldCaseMap.get(updatedCase.Id);
                changedFields = getChangedFields(updatedCase, oldCase);
            }else{
                changedFields = getFields(updatedCase);
            }
            externalFields = getExternalFields(updatedCase);
            system.debug('==JSON.serialize(externalFields)=='+JSON.serialize(externalFields));
            // If there are changes, create a CustomCaseChangeEvent and populate fields
            if (!changedFields.isEmpty()) {
                SalesforceUpdates__e  customEvent = new SalesforceUpdates__e (
                    Object_Type__c = 'Case',
                    RecordId__c = updatedCase.Id,
                    External_Ids__c = JSON.serialize(externalFields),
                    LastModifiedByID__c = updatedCase.LastModifiedById,
                    RecordTypeId__c = updatedCase.RecordTypeId,
                    ChangedFields__c = JSON.serialize(changedFields)
                );
                
                eventsToPublish.add(customEvent);
            }
        }
        
        // Publish the custom events
        if (!eventsToPublish.isEmpty()) {
            EventBus.publish(eventsToPublish);
        }
    }
    
    private static Map<String, Object> getChangedFields(Case updatedCase, Case oldCase) {
        Map<String, Object> changedFields = new Map<String, Object>();
        
        
        // Iterate through all fields on the Case object
        for (Schema.SObjectField field : Case.SObjectType.getDescribe().fields.getMap().values()) {
            String fieldName = String.valueOf(field);
            
            // Check if the field has changed
            if (oldCase.get(fieldName) != updatedCase.get(fieldName)) {
                changedFields.put(fieldName, updatedCase.get(fieldName));
            }
            
            
        }
        
        return changedFields;
    }
    
    private static Map<String, Object> getFields(Case updatedCase) {
        Map<String, Object> changedFields = new Map<String, Object>();
        
        
        // Iterate through all fields on the Contact object
        for (Schema.SObjectField field : Case.SObjectType.getDescribe().fields.getMap().values()) {
            String fieldName = String.valueOf(field);
            
            // Check if the field has changed
            if (updatedCase.get(fieldName) !=null) {
                changedFields.put(fieldName, updatedCase.get(fieldName));
            }
            
            
        }
        
        return changedFields;
    }
    
    private static Map<String, Object> getExternalFields(Case updatedCase) {
        
        Map<String, Object> externalFields = new Map<String, Object>();
        
        // Iterate through all fields on the Case object
        for (Schema.SObjectField field : Case.SObjectType.getDescribe().fields.getMap().values()) {
            String fieldName = String.valueOf(field);
            Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
            // Check if the field type is external id
            
            if(fieldDescribe.isExternalId()){
                externalFields.put(fieldName, updatedCase.get(fieldName));
            }
            
        }
        
        return externalFields;
    }
    // Added By FJ : Start of ZCSI-408
    public static void updateWIPBasedOnDestinationAndStatus(List<Case> newCases, Map<Id, Case> oldCaseMap){
        Id lifeVestRecId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('LifeVest CCR').getRecordTypeId();
        for(Case newCase : newCases){
            Case oldCase = oldCaseMap.get(newCase.Id);

            Boolean isChangedStatusToCancelled = oldCase.Status != newCase.Status && newCase.Status == 'Cancelled';
            if (isChangedStatusToCancelled) {
                newCase.WIP_State__c = '14 Cancellation Pending';
                continue;
            }

            if(newCase.RecordTypeId == lifeVestRecId){
                if(newCase.Destination__c == 'Billing'){
                    newCase.WIP_State__c='41 Confirmation Pending';
                    continue;
                }
                else if(newCase.Destination__c == 'Appeals'){
                    newCase.WIP_State__c='35 Appeals Med NEC';
                    continue;
                }
                else if(newCase.Destination__c == 'KX'){
                    newCase.WIP_State__c='30 KX Review - KX';
                    continue;
                }
                else if(newCase.Destination__c == 'PAP Confirmation'){
                    newCase.WIP_State__c='47 Pap Confirmation Pending';
                    continue;
                }
            }


            Boolean isChangedStatusFromCancelled = oldCase.Status != newCase.Status && oldCase.Status == 'Cancelled';
            if (isChangedStatusFromCancelled) {
                newCase.WIP_State__c = '01 Initial Intake WIP';
                continue;
            }
        }
    }
    // End of ZCSI-408.
    
  /*  public static void updateCaseRecords(List<Case> newRec){
        Set<Id> actIds= new Set<Id>();
        List<Case> caseList=new List<Case>();
        for(Case csRec:newRec){
            if(csRec.)
            if(mpRec.Name!='Payor Add Pending' && mpRec.PrimarySecondaryTertiary=='Primary'){
                actIds.add(mpRec.MemberId);
            }
        }
        if(!actIds.isEmpty()){
            List<Case> csRes=[SELECT Id,AccountId FROM Case WHERE AccountId IN :actIds];
            if(!csRes.isEmpty()){
                for(Case csRec:csRes){
                    csRec.Valid_Patient_Insurance_Name__c=true;
                    caseList.add(csRec);
                }
            }
        }
        if(!caseList.isEmpty()){
            update caseList;
        }
    }*/
}
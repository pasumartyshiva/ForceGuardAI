public class AccountTriggerHelper {
    
    public static void captureAndPublishChanges(List<Account> newAccounts, Map<Id, Account> oldAccountMap) {
        List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
		Account oldAccount;
        Map<String, Object> changedFields = new Map<String, Object>();
        Map<String, Object> externalFields = new Map<String, Object>();    
        for (Account updatedAccount : newAccounts) {
            if(oldAccount!=null){
                oldAccount = oldAccountMap.get(updatedAccount.Id);
            	changedFields = getChangedFields(updatedAccount, oldAccount);
            }else{
                changedFields = getFields(updatedAccount);
            }
           
            externalFields = getExternalFields(updatedAccount);
            system.debug('==JSON.serialize(externalFields)=='+JSON.serialize(externalFields));
            // If there are changes, create a CustomAccountChangeEvent and populate fields
            if (!changedFields.isEmpty()) {
                SalesforceUpdates__e  customEvent = new SalesforceUpdates__e (
                    Object_Type__c = 'Account',
                    RecordId__c = updatedAccount.Id,
                    External_Ids__c = JSON.serialize(externalFields),
                    LastModifiedByID__c = updatedAccount.LastModifiedbyId,
                    RecordTypeId__c = updatedAccount.RecordTypeId,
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
    
    private static Map<String, Object> getFields(Account updatedAccount) {
        Map<String, Object> changedFields = new Map<String, Object>();
        
        
        // Iterate through all fields on the Contact object
        for (Schema.SObjectField field : Account.SObjectType.getDescribe().fields.getMap().values()) {
            String fieldName = String.valueOf(field);
            
            // Check if the field has changed
            if (updatedAccount.get(fieldName) !=null) {
                changedFields.put(fieldName, updatedAccount.get(fieldName));
            }
            
            
        }
        
        return changedFields;
    }

    private static Map<String, Object> getChangedFields(Account updatedAccount, Account oldAccount) {
        Map<String, Object> changedFields = new Map<String, Object>();
    

        // Iterate through all fields on the Account object
        for (Schema.SObjectField field : Account.SObjectType.getDescribe().fields.getMap().values()) {
            String fieldName = String.valueOf(field);

            // Check if the field has changed
            if (oldAccount.get(fieldName) != updatedAccount.get(fieldName)) {
                changedFields.put(fieldName, updatedAccount.get(fieldName));
            }
          
            
        }

        return changedFields;
    }
    
    private static Map<String, Object> getExternalFields(Account updatedAccount) {
       
        Map<String, Object> externalFields = new Map<String, Object>();

        // Iterate through all fields on the Account object
        for (Schema.SObjectField field : Account.SObjectType.getDescribe().fields.getMap().values()) {
            String fieldName = String.valueOf(field);
            Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
            // Check if the field type is external id
            
            if(fieldDescribe.isExternalId()){
                externalFields.put(fieldName, updatedAccount.get(fieldName));
            }
            
        }

        return externalFields;
    }
    
}
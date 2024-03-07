public class contactTriggerHelper {
    public static void captureAndPublishChanges(List<Contact> newContact, Map<Id, Contact> oldContactMap) {
        List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
        Map<String, Object> changedFields = new Map<String, Object>();
        Contact oldContact;
        Map<String, Object> externalFields = new Map<String, Object>();
        for (Contact updatedContact : newContact) {
            if(oldContactMap!=null){
                oldContact = oldContactMap.get(updatedContact.Id);
                
                changedFields = getChangedFields(updatedContact, oldContact);
            }else{
                changedFields = getFields(updatedContact);
            }
            externalFields = getExternalFields(updatedContact);
            system.debug('==JSON.serialize(externalFields)=='+JSON.serialize(externalFields));
            // If there are changes, create a CustomContactChangeEvent and populate fields
            
            
            if (!changedFields.isEmpty()) {
                SalesforceUpdates__e  customEvent = new SalesforceUpdates__e (
                    Object_Type__c = 'Contact',
                    RecordId__c = updatedContact.Id,
                    External_Ids__c = JSON.serialize(externalFields),
                    LastModifiedByID__c = updatedContact.LastModifiedById,
                    RecordTypeId__c = updatedContact.RecordTypeId,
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
    
    private static Map<String, Object> getChangedFields(Contact updatedContact, Contact oldContact) {
        Map<String, Object> changedFields = new Map<String, Object>();
        
        
        // Iterate through all fields on the Contact object
        for (Schema.SObjectField field : Contact.SObjectType.getDescribe().fields.getMap().values()) {
            String fieldName = String.valueOf(field);
            
            // Check if the field has changed
            if (oldContact.get(fieldName) != updatedContact.get(fieldName)) {
                changedFields.put(fieldName, updatedContact.get(fieldName));
            }
            
            
        }
        
        return changedFields;
    }
    
    private static Map<String, Object> getFields(Contact updatedContact) {
        Map<String, Object> changedFields = new Map<String, Object>();
        
        
        // Iterate through all fields on the Contact object
        for (Schema.SObjectField field : Contact.SObjectType.getDescribe().fields.getMap().values()) {
            String fieldName = String.valueOf(field);
            
            // Check if the field has changed
            if (updatedContact.get(fieldName) !=null) {
                changedFields.put(fieldName, updatedContact.get(fieldName));
            }
            
            
        }
        
        return changedFields;
    }
    
    private static Map<String, Object> getExternalFields(Contact updatedContact) {
        
        Map<String, Object> externalFields = new Map<String, Object>();
        
        // Iterate through all fields on the Contact object
        for (Schema.SObjectField field : Contact.SObjectType.getDescribe().fields.getMap().values()) {
            String fieldName = String.valueOf(field);
            Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
            // Check if the field type is external id
            
            if(fieldDescribe.isExternalId()){
                externalFields.put(fieldName, updatedContact.get(fieldName));
            }
            
        }
        
        return externalFields;
    }
}
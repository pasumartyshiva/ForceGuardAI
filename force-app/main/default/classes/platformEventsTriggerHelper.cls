public without sharing class platformEventsTriggerHelper {
    
    /* Method Name: captureAndPublishChanges
* Description: The objectname, records updated via trigger are passed as parameters to this method. The method does the following things namely:
* Retreive all the external ID fields and their values in a Map - Map<Id, Map<String, object>> externalFieldsMap
* Retreive all fields that were updated on trigger update operation, it checks for old value and if there is a change, only then adds it to the Map - Map<Id, Map<String, object>> changedFieldsMap
* Also checks if object is Service Resource, then it will add the Service Resource's User record's Contact address in a separate platform event field - customEvent.RelatedRecordDetails__c
* There is a validation check to confirm if the record is not updated by integration user, if it is then we do not want to send this message to AWS event bridge, 
* because the record is likely updated by integration team in the first place
* Finally, it will create a platform event for every record that has been triggered (bulkified) and then published to AWS event bridge.
* */
    public static void captureAndPublishChanges(String objectName, List<sObject> newRecords, Map<Id, sObject> oldRecordMap) {
        try{
            List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
            sObject oldRecord; 
            Map<String, Object> changedFields = new Map<String, Object>();
            Map<String, Object> externalFields = new Map<String, Object>();  
            Map<String, Object> lookupFields = new Map<String, Object>();  
            Map<Id,Id> oldAccountIdMap = new Map<Id,Id>();
            Map<sObject,sObject> MapAccountOldNew = new Map<sObject,sObject> ();
            Map<Id, Map<String, object>> changedFieldsMap = new Map<Id, Map<String, object>>() ;
            Map<Id, object> changedFieldsRelatedMap = new Map<Id, object>() ;
            Map<Id, Map<String, object>> externalFieldsMap = new Map<Id, Map<String, object>>() ;
            Map<Id, Map<String, object>> lookupFieldsMap = new Map<Id, Map<String, object>>() ;
            for (sObject updatedAccount : newRecords) {
                oldAccountIdMap.put(updatedAccount.Id,oldRecordMap.get(updatedAccount.Id).Id);
                MapAccountOldNew.put(updatedAccount,oldRecordMap.get(updatedAccount.id));
            }
            map<sObject, Boolean> mapUserOrder = new map<sObject, Boolean>();
            id integrationUserId = getIntegegrationUserId();
            
            for(sObject obj: newRecords){
                if(obj.get('LastModifiedbyId') == integrationUserId){
                    mapUserOrder.put(obj,true);
                }else{
                    mapUserOrder.put(obj,false);
                }
            }
            if(objectName == 'ServiceResource'){
                changedFieldsRelatedMap = getServiceResourceChildRecords(newRecords);
            }
            System.debug('oldAccountIdMap=' + oldAccountIdMap);
            System.debug('MapAccountOldNew=' + MapAccountOldNew);
            String fieldName;
            Boolean RecordTypeIdExists = false;
            changedFieldsMap = getChangedFields(objectName, MapAccountOldNew);
            externalFieldsMap = getExternalFields(objectName,newRecords);
            lookupFieldsMap = getRelatedLookupFields(objectName,newRecords);
            List<Schema.SObjectField> sObjectFieldMap = new List<Schema.SObjectField>();
            sObjectFieldMap = getSchemaFieldInfo(objectName);
            for (Schema.SObjectField field : sObjectFieldMap) {
                fieldName = String.valueOf(field);
                if(fieldName == 'RecordTypeId'){
                    RecordTypeIdExists = true;
                    Break;
                }
                
            }
            Set<Id> UserIds = new Set<Id>();
            Map<Id,String> userIdMap = new Map<Id,String>();
            for (sObject updatedRecord : newRecords) {
                UserIds.add((Id)updatedRecord.get('LastModifiedbyId'));
            }
            List<user> listusers = new List<user>();
            listusers = [Select id, name from user where Id in: UserIds];
            for(user objuser: listusers){
                userIdMap.put(objuser.Id,objuser.Name);
            }
            for (sObject updatedRecord : newRecords) {
                if(mapUserOrder!=null || mapUserOrder.get(updatedRecord) == false){
                    oldRecord = oldRecordMap.get(updatedRecord.Id);
                    changedFields = changedFieldsMap.get(updatedRecord.id);
                    externalFields = externalFieldsMap.get(updatedRecord.id);
                    lookupFields = lookupFieldsMap.get(updatedRecord.id);
                    System.debug('==changedFields==' + changedFields);
                    system.debug('==externalFields=='+externalFields);
                    // If there are changes, create a CustomAccountChangeEvent and populate fields
                    if (!changedFields.isEmpty()) {
                        SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
                        customEvent.Object_Type__c = ObjectName;
                        customEvent.Event_Type__c = 'Update';
                        customEvent.RecordId__c = updatedRecord.Id;
                        customEvent.LastModifiedByID__c = (String)updatedRecord.get('LastModifiedbyId');
                        customEvent.LastModifiedByUser__c = userIdMap.get((Id)updatedRecord.get('LastModifiedbyId'));
                        if(RecordTypeIdExists){
                            customEvent.RecordTypeId__c = (String)updatedRecord.get('RecordTypeId')!=null?(String)updatedRecord.get('RecordTypeId'):null;   
                        }
                        customEvent.ChangedFields__c = JSON.serialize(changedFields);
                        customEvent.External_Ids__c = JSON.serialize(externalFields);
                        customEvent.RelatedRecordDetails__c = changedFieldsRelatedMap.get(updatedRecord.Id)!=null? JSON.serialize(changedFieldsRelatedMap.get(updatedRecord.Id)): null;
                        customEvent.RelatedRecordIds__c = JSON.serialize(lookupFields);
                        eventsToPublish.add(customEvent);
                    }
                }
                system.debug('==eventsToPublish=='+eventsToPublish);
                
            }
            // Publish the custom events
            if (!eventsToPublish.isEmpty()) {
                EventBus.publish(eventsToPublish);
                ErrorLogger.logError('Events' ,'Trigger', 'platformEventsTriggerHelper' , 'captureAndPublishChanges','', JSON.serialize(eventsToPublish), null, null);
            }
        }catch(exception e){
            
            //ErrorLogger.logError('Exception' ,'Trigger', 'platformEventsTriggerHelper' , 'captureAndPublishChanges', '',null, e, null);
        }
        
    }
    
    public static id getIntegegrationUserId(){
        try{
            id uId = [Select id from user where id='0056w000003gDGiAAM'].id;
            return uId;
        }catch(exception e){
            
            //ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'getIntegegrationUserId', '',null, e, null);
        }
        return null;
    }
    
    /* Method Name: captureAndPublishChangesonInsert
* Description: The objectname, records updated via trigger are passed as parameters to this method. The method does the following things namely:
* Retreive all the external ID fields and their values in a Map - Map<Id, Map<String, object>> externalFieldsMap
* Retreive all fields that were edited on trigger insert operation, it checks for null values and if not null, only then adds it to the Map - Map<Id, Map<String, object>> changedFieldsMap
* Also checks if object is Service Resource, then it will add the Service Resource's User record's Contact address in a separate platform event field - customEvent.RelatedRecordDetails__c
* There is a validation check to confirm if the record is not updated by integration user, if it is then we do not want to send this message to AWS event bridge, 
* because the record is likely updated by integration team in the first place
* Finally, it will create a platform event for every record that has been triggered (bulkified) and then published to AWS event bridge.
* */
    public static void captureAndPublishChangesonInsert(string objectName, List<sObject> newRecords) {
        try{
            List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
            Map<Id, Map<String, object>> changedFieldsMap = new Map<Id, Map<String, object>>() ;
            Map<Id, Map<String, object>> externalFieldsMap = new Map<Id, Map<String, object>>() ;
            Map<Id, Map<String, object>> lookupFieldsMap = new Map<Id, Map<String, object>>() ;
            Map<Id,sObject> MapAccountNew = new Map<Id,sObject> ();
            
            for (sObject updatedRecord : newRecords) {
                
                MapAccountNew.put(updatedRecord.Id,updatedRecord);
            }
            Map<Id, object> changedFieldsRelatedMap = new Map<Id, object>() ;
            map<sObject, Boolean> mapUserOrder = new map<sObject, Boolean>();
            id integrationUserId = getIntegegrationUserId();
            
            for(sObject obj: newRecords){
                if(obj.get('LastModifiedbyId') == integrationUserId){
                    mapUserOrder.put(obj,true);
                }else{
                    mapUserOrder.put(obj,false);
                }
            }
            if(objectName == 'ServiceResource'){
                changedFieldsRelatedMap = getServiceResourceChildRecords(newRecords);
            }
            Map<String, Object> changedFields = new Map<String, Object>();
            Map<String, Object> externalFields = new Map<String, Object>(); 
            Map<String, Object> lookupFields = new Map<String, Object>();  
            String fieldName;
            Boolean RecordTypeIdExists = false;
            changedFieldsMap = getFields(objectName,newRecords);
            externalFieldsMap = getExternalFields(objectName,newRecords);
            lookupFieldsMap = getRelatedLookupFields(objectName,newRecords);
            List<Schema.SObjectField> sObjectFieldMap = new List<Schema.SObjectField>();
            sObjectFieldMap = getSchemaFieldInfo(objectName);
            for (Schema.SObjectField field : sObjectFieldMap) {
                fieldName = String.valueOf(field);
                if(fieldName == 'RecordTypeId'){
                    RecordTypeIdExists = true;
                    Break;
                }
                
            }
            Set<Id> UserIds = new Set<Id>();
            Map<Id,String> userIdMap = new Map<Id,String>();
            for (sObject updatedRecord : newRecords) {
                UserIds.add((Id)updatedRecord.get('LastModifiedbyId'));
            }
            List<user> listusers = new List<user>();
            listusers = [Select id, name from user where Id in: UserIds];
            for(user objuser: listusers){
                userIdMap.put(objuser.Id,objuser.Name);
            }
            for (sObject updatedRecord : newRecords) {
                if(mapUserOrder!=null || mapUserOrder.get(updatedRecord) == false){
                    changedFields = changedFieldsMap.get(updatedRecord.id);
                    externalFields = externalFieldsMap.get(updatedRecord.id);
                    lookupFields = lookupFieldsMap.get(updatedRecord.id);
                    System.debug('==changedFields==' + changedFields);
                    system.debug('==externalFields=='+externalFields);
                    system.debug('==JSON.serialize(externalFields)=='+JSON.serialize(externalFields));
                    // If there are changes, create a CustomAccountChangeEvent and populate fields
                    if (!changedFields.isEmpty()) {
                        SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
                        customEvent.Object_Type__c = objectName;
                        customEvent.Event_Type__c = 'Insert';
                        customEvent.RecordId__c = updatedRecord.Id;
                        customEvent.LastModifiedByID__c = (String)updatedRecord.get('LastModifiedbyId');
                        customEvent.LastModifiedByUser__c = userIdMap.get((Id)updatedRecord.get('LastModifiedbyId'));
                        if(RecordTypeIdExists){
                            customEvent.RecordTypeId__c = (String)updatedRecord.get('RecordTypeId')!=null?(String)updatedRecord.get('RecordTypeId'):null;   
                        }
                        customEvent.RelatedRecordDetails__c = changedFieldsRelatedMap.get(updatedRecord.Id)!=null? JSON.serialize(changedFieldsRelatedMap.get(updatedRecord.Id)): null;
                        customEvent.ChangedFields__c = JSON.serialize(changedFields);
                        customEvent.External_Ids__c = JSON.serialize(externalFields);
                        customEvent.RelatedRecordIds__c = JSON.serialize(lookupFields);
                        eventsToPublish.add(customEvent);
                    }
                }
                
            }
            system.debug('==eventsToPublish=='+eventsToPublish);
            // Publish the custom events
            if (!eventsToPublish.isEmpty()) {
                EventBus.publish(eventsToPublish);
                
                ErrorLogger.logError('Events' ,'Trigger', 'platformEventsTriggerHelper' , 'captureAndPublishChangesonInsert','', JSON.serialize(eventsToPublish), null, null);
            }
        }catch(exception e){
            
            //ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'captureAndPublishChangesonInsert', '',null, e, null);
        }
        
    }
    
    /* Method Name: captureAndPublishChangeswithChildren
* Description: The objectname, records updated via trigger are passed as parameters to this method. The method does the following things namely:
* Retreive all the external ID fields and their values in a Map - Map<Id, Map<String, object>> externalFieldsMap
* Retreive all fields that were edited on trigger insert operation, it checks for null values and if not null, only then adds it to the Map - Map<Id, Map<String, object>> changedFieldsMap
* Retrieve all the child objects and their corresponding fields for the updated parent object ID.
* Also checks if object is Service Resource, then it will add the Service Resource's User record's Contact address in a separate platform event field - customEvent.RelatedRecordDetails__c
* There is a validation check to confirm if the record is not updated by integration user, if it is then we do not want to send this message to AWS event bridge, 
* because the record is likely updated by integration team in the first place
* Finally, it will create a platform event for every record that has been triggered (bulkified) and then published to AWS event bridge.
* */
    public static void captureAndPublishChangeswithChildren(String objectName, List<sObject> newRecords, Map<Id, sObject> oldRecordMap) {
        try{
            List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
            sObject oldRecord;
            Map<String, Object> changedFields = new Map<String, Object>();
            Map<Id, Map<String, object>> childObjFields = new Map<Id, Map<String, object>>() ;
            Map<String, Object> externalFields = new Map<String, Object>();  
            Map<Id,Id> oldAccountIdMap = new Map<Id,Id>();
            Map<Id,sObject> MapAccountNew = new Map<Id,sObject> ();
            Map<sObject,sObject> MapAccountOldNew = new Map<sObject,sObject> ();
            Map<Id, Map<String, object>> changedFieldsMap = new Map<Id, Map<String, object>>() ;
            Map<Id, Map<String, object>> externalFieldsMap = new Map<Id, Map<String, object>>() ;
            List<String> fields = new List<String>();
            String fieldName;
            for (sObject updatedAccount : newRecords) {
                oldAccountIdMap.put(updatedAccount.Id,oldRecordMap.get(updatedAccount.Id).Id);
                MapAccountOldNew.put(updatedAccount,oldRecordMap.get(updatedAccount.id));
                MapAccountNew.put(updatedAccount.Id,updatedAccount);
            }
            
            Platform_Event_Substructure__mdt mc = Platform_Event_Substructure__mdt.getInstance(objectName);
            List<Platform_Events_Keys__mdt> pKeys = Platform_Events_Keys__mdt.getAll().values();
            Map<String,String> MapObjKey = new Map<String,String>();
            for (Platform_Events_Keys__mdt Key: pKeys) {
                if(Key.Platform_Events_Substructure__c == mc.Id){
                    MapObjKey.put(Key.Child_Object_Name__c,Key.Primary_Key__c );
                }
            }
            Map<id, List<sObject>> childmap= new Map<id, List<sObject>>();
            Map<Id, Map<String,String>>  mapChildQuerywithMaster = new  Map<Id, Map<String,String>>();
            for(id ObjId: MapAccountNew.keyset()){
                Map<String,String>  mapChildQuery = new  Map<String,String>();
                
                for(String objName: MapObjKey.keyset()){
                    for (Schema.SObjectField field : Schema.getGlobalDescribe().get(objName).getDescribe().fields.getMap().values()) {
                        fieldName = String.valueOf(field);
                        fields.add(fieldName);
                    }
                    String fResult = '';
                    if (!fields.isEmpty()) {
                        fResult = fields[0];
                        
                        for (Integer i = 1; i < fields.size(); i++) {
                            fResult += ', ' + fields[i];
                        }
                    }
                    
                    System.debug('fResult=' + fResult);
                    String queryString = 'SELECT '+fResult+' FROM '+objName+' WHERE '+ MapObjKey.get(objName)+' = :'+ObjId;
                    mapChildQuery.put(objName,queryString);
                    mapChildQuerywithMaster.put(ObjId,mapChildQuery);
                    List<sObject> childobjectRecords = Database.query(queryString);
                }
            }
            List<SObject> resultList = new List<SObject>();
            Map<String, List<SObject>> mapChildResults = new Map<String, List<SObject>>();
            Map<Id,Map<String, List<SObject>>> mapChildResultswithId = new Map<Id, Map<String, List<SObject>>>();
            for(Id ObjId: mapChildQuerywithMaster.Keyset()){
                for (String objName : mapChildQuerywithMaster.get(ObjId).values()) {
                    try {
                        Map<String,String>  mapChildQuery = new  Map<String,String>();
                        mapChildQuery = mapChildQuerywithMaster.get(ObjId);
                        List<SObject> queryResult = Database.query(mapChildQuery.get(objName));
                        mapChildResults.put(objName,queryResult);
                        mapChildResultswithId.put(ObjId,mapChildResults);
                    } catch (Exception e) {
                        // Handle any exceptions or errors during query execution
                        System.debug('Error executing query: ' + objName);
                        System.debug('Error message: ' + e.getMessage());
                    }
                }
            }
            Map<String,Map<Id, Map<String, object>>> mapChildfields = new Map<String,Map<Id, Map<String, object>>> ();
            for(Id objId: mapChildResultswithId.keyset()){
                for(List<Object> objName: mapChildResultswithId.get(objId).values()){
                    Map<String,List<SObject>>  mapChildQuery = new  Map<String,List<SObject>>();
                    mapChildQuery = mapChildResultswithId.get(objId);
                    //childObjFields = getFields(objName,mapChildQuery.values());
                    //mapChildfields.put(objName,childObjFields);
                }
            }
            
            //childObjFields = getFields(objectName,newRecords);
            System.debug('oldAccountIdMap=' + oldAccountIdMap);
            System.debug('MapAccountOldNew=' + MapAccountOldNew);
            
            Boolean RecordTypeIdExists = false;
            changedFieldsMap = getChangedFields(objectName, MapAccountOldNew);
            externalFieldsMap = getExternalFields(objectName,newRecords);
            for (Schema.SObjectField field : Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().values()) {
                fieldName = String.valueOf(field);
                if(fieldName == 'RecordTypeId'){
                    RecordTypeIdExists = true;
                    Break;
                }
                
            }
            for (sObject updatedRecord : newRecords) {
                
                oldRecord = oldRecordMap.get(updatedRecord.Id);
                changedFields = changedFieldsMap.get(updatedRecord.id);
                externalFields = externalFieldsMap.get(updatedRecord.id);
                System.debug('==changedFields==' + changedFields);
                system.debug('==externalFields=='+externalFields);
                // If there are changes, create a CustomAccountChangeEvent and populate fields
                if (!changedFields.isEmpty()) {
                    SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
                    customEvent.Object_Type__c = ObjectName;
                    customEvent.Event_Type__c = 'Update';
                    customEvent.RecordId__c = updatedRecord.Id;
                    customEvent.LastModifiedByID__c = (String)updatedRecord.get('LastModifiedbyId');
                    if(RecordTypeIdExists){
                        customEvent.RecordTypeId__c = (String)updatedRecord.get('RecordTypeId')!=null?(String)updatedRecord.get('RecordTypeId'):null;   
                    }
                    customEvent.ChangedFields__c = JSON.serialize(changedFields);
                    customEvent.External_Ids__c = JSON.serialize(externalFields);
                    
                    
                    eventsToPublish.add(customEvent);
                }
            }
            system.debug('==eventsToPublish=='+eventsToPublish);
            // Publish the custom events
            if (!eventsToPublish.isEmpty()) {
                EventBus.publish(eventsToPublish);
                
                ErrorLogger.logError('Events' ,'Trigger', 'platformEventsTriggerHelper' , 'captureAndPublishChangeswithChildren','', JSON.serialize(eventsToPublish), null, null);
            }
        }catch(exception e){
            
            // ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'captureAndPublishChangeswithChildren', '',null, e, null);
        }
        
    }
    
    /* Method Name: getServiceResourceChildRecords
* Description: This method will retreive the Service Resource reecord's related user record's Contact's Address field and then return as a map - Map<Id, object> mapContactAddress
* The Service Resource has a user lookup field called RelatedRecordID. We get all the relatedrecordIds for all the service resource records updated in the trigger in a map - mapUserServiceResource
* Then we get all the contactIds for the User records in a map - mapUserContact
* Then finally we map the Service Resource Id with the corresponding contact record's address field (mailingaddress) in a map - mapContactAddress
* */
    
    public static Map<Id, Object> getServiceResourceChildRecords(List<ServiceResource> newRecords) {
        try{
            Map<String, Object> changedFields = new Map<String, Object>();
            Map<Id, Object> changedFieldsMap = new Map<Id, Object>() ;
            Set<Id> userIds = new Set<Id>();
            Set<Id> contactIds = new Set<Id>();
            Map<Id, Id> mapUserContact = new Map<Id, Id>() ;
            Map<Id, Id> mapUserServiceResource = new Map<Id, Id>() ;
            Map<Id, object> mapContactAddress = new Map<Id, object>() ;
            for(ServiceResource Sr: newRecords){
                userIds.add(Sr.RelatedRecordId);
                mapUserServiceResource.put(Sr.RelatedRecordId, Sr.Id);
            }
            List<user> listUsers = new List<user>();
            listUsers = [Select contactid from user where id in: userIds and isactive=true];
            
            for(user u: listUsers){
                mapUserContact.put(u.contactId,u.id);
            }
            
            List<Contact> listContact = new List<Contact>();
            listContact = [Select id, mailingaddress from contact where id in: mapUserContact.keyset()];
            
            for(contact objc: listContact){
                mapContactAddress.put(mapUserServiceResource.get(mapUserContact.get(objc.id)), objc.MailingAddress);
            }
            system.debug('==mapContactAddress=='+mapContactAddress);
            system.debug('==mapUserContact=='+mapUserContact);
            system.debug('==mapUserServiceResource=='+mapUserServiceResource);
            return mapContactAddress;
        }catch(exception e){
            
            //ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'getServiceResourceChildRecords', '',null, e, null);
        }
        return null;
    }
    
    /* Method Name: getChangedFields
* Description: This method returns the entire list of fields for a object with their corresponding values only if they are edited.
* The changedFields map will store all the fields as fieldlabel, fieldvalue if and only if the value was changed in trigger operation
* The changedFieldsMap map will then store the changed values along with the label for all the record ids in a trigger update operation (bulkified)
* */
    
    public static Map<Id, Map<String, object>> getChangedFields( String objectName, Map<sObject,sObject> MapObjectOldNew) {
        try{
            Map<String, object> changedFields = new Map<String, object>();
            Map<Id, Map<String, object>> changedFieldsMap = new Map<Id, Map<String, object>>() ;
            System.debug('MapObjectOldNew=' + MapObjectOldNew);
            for(sObject Acc: MapObjectOldNew.keyset()){
                changedFields = new Map<String, object>();
                sObject oldRecord = MapObjectOldNew.get(Acc);
                
                List<Schema.SObjectField> sObjectFieldMap = new List<Schema.SObjectField>();
                sObjectFieldMap = getSchemaFieldInfo(objectName);
                // Iterate through all fields on the object
                for (Schema.SObjectField field : sObjectFieldMap) {
                    String fieldName = String.valueOf(field);
                    
                    // Check if the field has changed
                    if (oldRecord.get(fieldName) != Acc.get(fieldName)) {
                        changedFields.put(fieldName, Acc.get(fieldName));
                    }
                    
                    
                }
                changedFieldsMap.put(Acc.Id,changedFields);
            }
            System.debug('changedFieldsMap=' + changedFieldsMap);
            
            return changedFieldsMap;
        }catch(exception e){
            
            //ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'getChangedFields', '',null, e, null);
        }
        return null;
        
    }
    
    /* Method Name: getExternalFields
* Description: This method returns the entire list of external ID fields for a object with their corresponding values only if they are not null.
* The externalFields map will store all the external ID fields as fieldlabel, fieldvalue
* The externalFieldsMap map will then store the values along with the label for all the record ids in a trigger update operation (bulkified)
* */
    public static Map<Id, Map<String, Object>> getExternalFields( String objectName, List<sObject> newRecords) {
        try{
            Map<String, Object> externalFields = new Map<String, Object>();
            Map<Id, Map<String, Object>> externalFieldsMap = new Map<Id, Map<String, Object>>() ;
            List<Schema.SObjectField> sObjectFieldMap = new List<Schema.SObjectField>();
            sObjectFieldMap = getSchemaFieldInfo(objectName);
            Map<string, Schema.DescribeFieldResult> externalFieldNamesToDescribe = new Map<string, Schema.DescribeFieldResult>();
            for (Schema.SObjectField field : sObjectFieldMap) {
                String fieldName = String.valueOf(field);
                Schema.DescribeFieldResult fieldDescribe = field.getDescribe(); 

                if(fieldDescribe.isExternalId()) {
                    externalFieldNamesToDescribe.put(fieldName, fieldDescribe);
                }
            }
            for(sObject Acc: newRecords){
                externalFieldsMap = new Map<Id, Map<String, Object>>() ;
                // Iterate through all fields on the Account object
                for (String fieldName : externalFieldNamesToDescribe.keySet()) {
                    if(Acc.get(fieldName) !=null){
                        externalFields.put(fieldName, Acc.get(fieldName));
                    }                    
                }
                externalFieldsMap.put(Acc.Id,externalFields);
            }System.debug('externalFieldsMap=' + externalFieldsMap);
            return externalFieldsMap;
        }catch(exception e){
            
            //ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'getExternalFields', '',null, e, null);
        }
        return null;
        
        
    }
    
    /* Method Name: getRelatedLookupFields
* Description: This method returns the entire list of Lookup fields for a object with their corresponding values only if they are not null.
* The lookupFields map will store all the Lookup fields as fieldlabel, fieldvalue
* The lookupFieldsFieldsMap map will then store the values along with the label for all the record ids in a trigger update operation (bulkified)
* */
    public static Map<Id, Map<String, Object>> getRelatedLookupFields( String objectName, List<sObject> newRecords) {
        try{
            Map<String, Object> lookupFieldsMap = new Map<String, Object>();
            Map<Id, Map<String, Object>> lookupFieldsReturnMap = new Map<Id, Map<String, Object>>() ;
            Set<String> LookupNames = new Set<String>();
            Map<String, Schema.SObjectField> fieldMap = new Map<String, Schema.SObjectField>();
            List<Schema.SObjectField> sObjectFieldMap = new List<Schema.SObjectField>();
            sObjectFieldMap = getSchemaFieldInfo(objectName);

            fieldMap = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap();

            Map<String, Schema.DisplayType> fieldNamesToDisplayType = new Map<String, Schema.DisplayType>();
            for (Schema.SObjectField field : sObjectFieldMap) {
                String fieldName = String.valueOf(field);
                Schema.DisplayType fielddataType = fieldMap.get(fieldName).getDescribe().getType();
                fieldNamesToDisplayType.put(fieldName, fielddataType);
            }

            for(sObject Acc: newRecords){
                lookupFieldsMap = new Map<String, Object>();
                // Iterate through all fields on the Account object
                
                for (Schema.SObjectField field : sObjectFieldMap) {
                    String fieldName = String.valueOf(field);
                    // Check if the field type is lookup id
                    if(fieldNamesToDisplayType.get(fieldName) == Schema.DisplayType.REFERENCE) {
                        if(Acc.get(fieldName)!=null){
                            lookupFieldsMap.put(fieldName, Acc.get(fieldName));
                        }
                    }    
                }
                lookupFieldsReturnMap.put(Acc.Id,lookupFieldsMap);
            }System.debug('lookupFieldsReturnMap=' + lookupFieldsReturnMap);
            return lookupFieldsReturnMap;
        }catch(exception e){
            
            //ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'getRelatedLookupFields', '',null, e, null);
        }
        return null;
        
        
    }
    
    /* Method Name: getExternalFields
* Description: This method returns the entire list of fields for a object with their corresponding values only if they are not null.
* The changedFields map will store all the fields as fieldlabel, fieldvalue only if they are not null
* The changedFieldsMap map will then store the values along with the label for all the record ids in a trigger update operation (bulkified)
* */
    public static Map<Id, Map<String, Object>> getFields(string objectName, List<sObject> newRecords) {
        try{
            Map<String, Object> changedFields = new Map<String, Object>();
            Map<Id, Map<String, Object>> changedFieldsMap = new Map<Id, Map<String, Object>>() ;
            
            for(sObject Acc: newRecords){
                changedFields = new Map<String, Object>();
                List<Schema.SObjectField> sObjectFieldMap = new List<Schema.SObjectField>();
                sObjectFieldMap = getSchemaFieldInfo(objectName);
                // Iterate through all fields on the Contact object
                for (Schema.SObjectField field : sObjectFieldMap) {
                    String fieldName = String.valueOf(field);
                    
                    // Check if the field has changed
                    if (Acc.get(fieldName) !=null) {
                        changedFields.put(fieldName, Acc.get(fieldName));
                    }
                    
                }
                changedFieldsMap.put(Acc.Id, changedFields);
                System.debug('changedFieldsMap=' + changedFieldsMap);
            }
            return changedFieldsMap;
        }catch(exception e){
            
            //ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'getFields', '',null, e, null);
        }
        return null;
        
    }
    
    /* Method Name: getRecordTypeId
* Description: This is a helper method to fetch the recordtype id for each object based on the record that was updated in trigger context
* */
   /* private static Id getRecordTypeId(string objectName, String developername){
        
        try{
            String recordtypeId;
            String queryString = 'SELECT id, developername, sobjecttype from recordtype ';
            if(developername!=null) {
                queryString += ' Where developername = :developername';
            }
            if(objectName!=null){
                queryString += ' AND sobjecttype = :objectName';
            }
            List<sObject> RecordtypeIDObject = Database.query(queryString);
            recordtypeId = JSON.serialize(RecordtypeIDObject[0].id);
            System.debug('recordtypeId=' + recordtypeId);
            return recordtypeId;
        }catch(exception e){
            //ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'getRecordTypeId', '',null, e, null);
        }
        return null;
        
        
    }*/
    
    public static void captureSendtoEpicor(List<ReturnOrder> newRecords, Map<Id, ReturnOrder> oldCaseMap) {
        
        try{
            List<ReturnOrder> newRecordstoPublish = new List<ReturnOrder>();
            Set<id> returnOrderIds = new Set<Id>();
            Map<id,List<ReturnOrderLineItem >> mapRelatedOrderItems = new Map<id,List<ReturnOrderLineItem>>();
            List<String> fields = new List<String>();
            List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
            String fieldName, fieldName2;
            Map<String, Object> orderChangedFields = new Map<String, Object>();
            Map<String, Object> orderItemchangedFields = new Map<String, Object>();
            Map<String, Object> productChangedFields = new Map<String, Object>();
            Map<Id, Map<String, Object>> orderItemFieldsMap = new Map<Id, Map<String, Object>>() ;
            Map<Id, List<ReturnOrderLineItem>> orderToOrderItemsMap = new Map<Id, List<ReturnOrderLineItem>>();
            Map<Id, Map<String, Object>>  orderFieldsMap = new Map<Id, Map<String, Object>> () ;
            List<Schema.SObjectField> listReturnOrderSchema = new List<Schema.SObjectField>();
            List<Schema.SObjectField> listReturnOrderItemsSchema = new List<Schema.SObjectField>();
            List<Schema.SObjectField> listProductSchema = new List<Schema.SObjectField>();
            ReturnOrder oldRecord = new ReturnOrder();
            for(ReturnOrder obj: newRecords){
                oldRecord = new ReturnOrder();
                oldRecord = oldCaseMap.get(obj.Id);
                if(obj.Send_to_Epicor__c == true && oldRecord.Send_to_Epicor__c == false){
                    newRecordstoPublish.add(obj);
                    returnOrderIds.add(obj.Id);
                }
            }
            
            map<ReturnOrder, Boolean> mapUserOrder = new map<ReturnOrder, Boolean>();
            id integrationUserId = getIntegegrationUserId();
            
            for(ReturnOrder obj: newRecords){
                if(obj.lastmodifiedbyId == integrationUserId){
                    mapUserOrder.put(obj,true);
                }else{
                    mapUserOrder.put(obj,false);
                }
            }
            Map<Id, ReturnOrder> updatedOrdersMap = new Map<Id, ReturnOrder>(newRecordstoPublish);
            Set<Id> RelatedProductSet =  new Set<Id> ();
            List<Schema.SObjectField> ReturnOrderLineItemFieldMap = new List<Schema.SObjectField>();
            ReturnOrderLineItemFieldMap = getSchemaFieldInfo('ReturnOrderLineItem');
            // Retrieve OrderItem records related to updated Orders
            for (Schema.SObjectField field : ReturnOrderLineItemFieldMap) {
                fieldName = String.valueOf(field);
                fields.add(fieldName);
            }
            
            String fResult = '';
            if (!fields.isEmpty()) {
                fResult = fields[0];
                
                for (Integer i = 1; i < fields.size(); i++) {
                    fResult += ', ' + fields[i];
                }
            }
            
            System.debug('fResult=' + fResult);
            String queryString = 'SELECT '+fResult+' FROM ReturnOrderLineItem WHERE ReturnOrderId IN :returnOrderIds';
            List<ReturnOrderLineItem> orderItemRecords = Database.query(queryString);
            
            for(ReturnOrderLineItem ROLI: orderItemRecords){
                RelatedProductSet.add(ROLI.Product2Id);
            }
            fields = new List<String>();
            List<Schema.SObjectField> Product2FieldMap = new List<Schema.SObjectField>();
            Product2FieldMap = getSchemaFieldInfo('Product2');
            // Retrieve Product2 records related to updated Orders
            for (Schema.SObjectField field : Product2FieldMap) {
                fieldName = String.valueOf(field);
                fields.add(fieldName);
            }
            fResult = '';
            if (!fields.isEmpty()) {
                fResult = fields[0];
                
                for (Integer i = 1; i < fields.size(); i++) {
                    fResult += ', ' + fields[i];
                }
            }
            
            System.debug('fResult=' + fResult);
            queryString = 'SELECT '+fResult+' FROM Product2 WHERE Id IN :RelatedProductSet';
            List<Product2> product2Records = Database.query(queryString);
            Map<id,Product2> mapProductList = new Map<id,Product2>();
            for(Product2 objP: product2Records){
                mapProductList.put(objP.id,objP);
            }
            
            for (ReturnOrderLineItem orderItem : orderItemRecords) {
                if (!orderToOrderItemsMap.containsKey(orderItem.ReturnOrderId)) {
                    orderToOrderItemsMap.put(orderItem.ReturnOrderId, new List<ReturnOrderLineItem>());
                }
                orderToOrderItemsMap.get(orderItem.ReturnOrderId).add(orderItem);
            }
            
            Map<id,Product2> mapProduct2 = new Map<id,Product2>();
            for(ReturnOrderLineItem orderItem : orderItemRecords){
                if(orderItem.Product2Id !=null){
                    mapProduct2.put(orderItem.Id,mapProductList.get(orderItem.Product2Id));
                }
            }
            
            listReturnOrderSchema = getSchemaFieldInfo('ReturnOrder');
            listReturnOrderItemsSchema = getSchemaFieldInfo('ReturnOrderLineItem');
            listProductSchema = getSchemaFieldInfo('Product2');
            
            Set<Id> UserIds = new Set<Id>();
            Map<Id,String> userIdMap = new Map<Id,String>();
            for (sObject updatedRecord : newRecords) {
                UserIds.add((Id)updatedRecord.get('LastModifiedbyId'));
            }
            List<user> listusers = new List<user>();
            listusers = [Select id, name from user where Id in: UserIds];
            for(user objuser: listusers){
                userIdMap.put(objuser.Id,objuser.Name);
            }
            
            for (ReturnOrder updatedOrder : updatedOrdersMap.values()) {
                orderChangedFields = new Map<String, Object>();
                if(mapUserOrder!=null || mapUserOrder.get(updatedOrder) == false){
                    for (Schema.SObjectField field : listReturnOrderSchema) {
                        fieldName = String.valueOf(field);
                        if (updatedOrder.get(fieldName) !=null) {
                            orderChangedFields.put(fieldName, updatedOrder.get(fieldName));
                        }
                        
                    }
                    orderItemFieldsMap = new Map<Id, Map<String, Object>>() ;
                    
                    // Retrieve related OrderItem records using the map
                    List<ReturnOrderLineItem> relatedOrderItems = orderToOrderItemsMap.get(updatedOrder.Id);
                    
                    if (relatedOrderItems != null) {
                        //ParenttoOrderItemsMap.put(updatedOrder,relatedOrderItems);
                        for (ReturnOrderLineItem orderItem : relatedOrderItems) {
                            
                            orderItemchangedFields = new Map<String, Object>();
                            productChangedFields = new Map<String, Object>();
                            for (Schema.SObjectField field : listReturnOrderItemsSchema) {
                                fieldName = String.valueOf(field);
                                if (orderItem.get(fieldName) !=null) {
                                    if(fieldName == 'Product2Id'){
                                        product2 objprod = new product2();
                                        objprod = mapProduct2.get(orderItem.id);
                                        for (Schema.SObjectField field2 : listProductSchema) {
                                            fieldName2 = String.valueOf(field2);
                                            productChangedFields.put(fieldName2,objprod.get(fieldName2));
                                        }
                                    }
                                    if(fieldName == 'Product2Id'){
                                        orderItemchangedFields.put('Product2Id', productChangedFields);
                                    }else{
                                        orderItemchangedFields.put(fieldName, orderItem.get(fieldName));
                                    }
                                    
                                    
                                }
                            }
                            orderItemFieldsMap.put(orderItem.id,orderItemchangedFields);
                        }
                    }
                    orderChangedFields.put('ReturnOrderLineItems',orderItemFieldsMap.values());
                    orderFieldsMap.put(updatedOrder.Id,orderChangedFields);
                    
                    SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
                    customEvent.Object_Type__c = 'Return Order';
                    customEvent.Event_Type__c = 'EPICOR Return Order Update event';
                    customEvent.RecordId__c = updatedOrder.id;
                    customEvent.LastModifiedByID__c = updatedOrder.LastModifiedByID;
                    customEvent.LastModifiedByUser__c = userIdMap.get(updatedOrder.LastModifiedbyId);
                    customEvent.ChangedFields__c = JSON.serialize(orderFieldsMap.get(updatedOrder.id));
                    
                    eventsToPublish.add(customEvent);
                }
            }
            if (!eventsToPublish.isEmpty()) {
                EventBus.publish(eventsToPublish);
                ErrorLogger.logError('Events' ,'Trigger', 'platformEventsTriggerHelper' , 'captureSendtoEpicor','', JSON.serialize(eventsToPublish), null, null);
                
            }
        }catch(exception e){
            
            //ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'captureSendtoEpicor', '',null, e, null);
        }
        
    }
    
    public static List<Schema.SObjectField> getSchemaFieldInfo(String sObjectName) {
        try{
            List<Schema.SObjectField> listsObjectField = new List<Schema.SObjectField>();
            for (Schema.SObjectField field : Schema.getGlobalDescribe().get(sObjectName).getDescribe().fields.getMap().values()) {
                listsObjectField.add(field);
            }
            if(listsObjectField.size()>0){
                return listsObjectField;
            }else{
                return null;
            }
        }catch(exception e){
            
            //ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'getSchemaFieldInfo', '',null, e, null);
        }
        return null;
        
        
    }
    
    public static void captureAndPublishChangesforBTMemo(List<Case> newRecords, Map<Id, Case> oldRecordMap) {
        try{
            List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
            Map<id,id> mapcaseAccountIds = new Map<id,id>();
            Map<id,id> mapAccountMemIds = new Map<id,id>();
            Map<id,Memberplan> mapAccountMemberPlan = new Map<id,Memberplan>();
            Map<id,List<Memberplan>> mapAMP = new Map<id,List<Memberplan>>();
            Map<id,Memberplan> mapAccountPurchaserPlan = new Map<id,Memberplan>();
            Set<Id> MIds = new Set<Id>();
            Set<Id> PPIds = new Set<Id>();
            String strRequest;
            Map<String,String> EnumRecords=new Map<String,String>();
            String fieldName, fieldName2;        
            List<String> fields = new List<String>();
            Map<String, List<sObject>>  orderFieldsMap = new Map<String, List<sObject>> () ;
            Set<String> MemIds = new Set<String>();
            for (Case csRec : newRecords) {
                mapcaseAccountIds.put(csRec.AccountId,csRec.id);
                MemIds.add(csRec.AccountId);
            }
            List<Schema.SObjectField> MPObjectField = new List<Schema.SObjectField>();
            MPObjectField = getSchemaFieldInfo('MemberPlan');
            List<Schema.SObjectField> PPObjectField = new List<Schema.SObjectField>();
            PPObjectField = getSchemaFieldInfo('PurchaserPlan');
            List<Schema.SObjectField> CBObjectField = new List<Schema.SObjectField>();
            CBObjectField = getSchemaFieldInfo('CoverageBenefit');
            for (Schema.SObjectField field : MPObjectField) {
                fieldName = String.valueOf(field);
                fields.add(fieldName);
            }
            String fResult = '';
            if (!fields.isEmpty()) {
                fResult = fields[0];
                
                for (Integer i = 1; i < fields.size(); i++) {
                    fResult += ', ' + fields[i];
                }
            }
            
            System.debug('fResult=' + fResult);
            string str1 = 'Primary';
            String queryString = 'SELECT '+fResult+' FROM MemberPlan WHERE MemberId IN :MemIds and PrimarySecondaryTertiary =:str1';
            system.debug('=queryString='+queryString);
            List<MemberPlan> memberPlanRecords = new List<MemberPlan>();
            memberPlanRecords = Database.query(queryString);
            system.debug('=memberPlanRecords='+memberPlanRecords);
            
            for(MemberPlan objMP: memberPlanRecords){
                if(!mapAccountMemberPlan.containsKey(objMP.MemberId)){
                    mapAMP.put(objMP.MemberId, new List<MemberPlan>());
                    mapAccountMemberPlan.put(objMP.MemberId,objMP);
                }
                mapAMP.get(objMP.MemberId).add(objMP);
                mapAccountMemIds.put(objMP.MemberId,objMP.Id);
                if(!mapAccountPurchaserPlan.containsKey(objMP.PlanId)){
                    mapAccountPurchaserPlan.put(objMP.PlanId,objMP);
                    PPIds.add(objMP.PlanId);
                }
                MIds.add(objMP.Id);
            }
            system.debug('=MIds='+MIds);
            system.debug('=mapAccountPurchaserPlan='+mapAccountPurchaserPlan);
            
            fieldName = '';
            fields = new List<String>();
            for (Schema.SObjectField field : PPObjectField) {
                fieldName = String.valueOf(field);
                fields.add(fieldName);
            }
            fResult = '';
            if (!fields.isEmpty()) {
                fResult = fields[0];
                
                for (Integer i = 1; i < fields.size(); i++) {
                    fResult += ', ' + fields[i];
                }
            }
            
            System.debug('fResult=' + fResult);
            //string str1 = 'Primary';
            queryString = 'SELECT '+fResult+' FROM PurchaserPlan WHERE Id IN :PPIds';
            system.debug('=queryString='+queryString);
            List<PurchaserPlan> purchasePlanRecords = Database.query(queryString);
            system.debug('=purchasePlanRecords='+purchasePlanRecords);
            Map<Id,PurchaserPlan> mapPP = new Map<Id,PurchaserPlan>();
            Map<Id,List<PurchaserPlan>> mapAcctPP = new Map<Id,List<PurchaserPlan>>();
            for(PurchaserPlan objPP: purchasePlanRecords){
                mapPP.put(objPP.id,objPP);
            }
            
            for(MemberPlan objMP: memberPlanRecords){
                if(objMP.planId!=null){
                    PurchaserPlan objPP = mapPP.get(objMP.planId);
                    if(!mapAcctPP.containsKey(objMP.MemberId)){
                        mapAcctPP.put(objMP.MemberId,new List<PurchaserPlan>());
                    }
                    mapAcctPP.get(objMP.MemberId).add(objPP);
                    
                }
                
            }
            
            
            fieldName = '';
            fields = new List<String>();
            for (Schema.SObjectField field : CBObjectField) {
                fieldName = String.valueOf(field);
                fields.add(fieldName);
            }
            fResult = '';
            if (!fields.isEmpty()) {
                fResult = fields[0];
                
                for (Integer i = 1; i < fields.size(); i++) {
                    fResult += ', ' + fields[i];
                }
            }
            
            System.debug('fResult=' + fResult);
            //string str1 = 'Primary';
            queryString = 'SELECT '+fResult+' FROM CoverageBenefit WHERE MemberPlanId IN :MIds';
            system.debug('=queryString='+queryString);
            List<CoverageBenefit> coverageBenefitRecords = Database.query(queryString);
            system.debug('=coverageBenefitRecords='+coverageBenefitRecords);
            
            Map<Id,List<CoverageBenefit>> mapCV = new Map<Id,List<CoverageBenefit>>();
            Map<Id,List<CoverageBenefit>> mapAcctCV = new Map<Id,List<CoverageBenefit>>();
            for(CoverageBenefit objCV: coverageBenefitRecords){
                if(!mapCV.containsKey(objCV.MemberPlanId)){
                    mapCV.put(objCV.MemberPlanId,new List<CoverageBenefit>());
                }
                mapCV.get(objCV.MemberPlanId).add(objCV);
            }
            
            Set<Id> UserIds = new Set<Id>();
            Map<Id,String> userIdMap = new Map<Id,String>();
            for (sObject updatedRecord : newRecords) {
                UserIds.add((Id)updatedRecord.get('LastModifiedbyId'));
            }
            
            List<user> listusers = new List<user>();
            listusers = [Select id, name from user where Id in: UserIds];
            for(user objuser: listusers){
                userIdMap.put(objuser.Id,objuser.Name);
            }        
            
            for (Case updatedOrder : newRecords) {
                orderFieldsMap = new Map<String, List<sObject>> ();
                orderFieldsMap.put('MemberPlanRecords',mapAMP.get(updatedOrder.AccountId));
                orderFieldsMap.put('PurchasePlanRecords',mapAcctPP.get(updatedOrder.AccountId));
                orderFieldsMap.put('CoverageBenefitRecords',mapCV.get(mapAccountMemIds.get(updatedOrder.AccountId)));
                SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
                customEvent.Object_Type__c = 'Case';
                customEvent.Event_Type__c = 'Brightree Memo';
                customEvent.RecordId__c = updatedOrder.id;
                customEvent.LastModifiedByID__c = updatedOrder.LastModifiedByID;
                customEvent.LastModifiedByUser__c = userIdMap.get(updatedOrder.LastModifiedbyId);
                customEvent.ChangedFields__c = JSON.serialize(orderFieldsMap);
                System.debug('JSON.serialize(orderFieldsMap)=' + orderFieldsMap);
                eventsToPublish.add(customEvent);
            }
            System.debug('eventsToPublish=' + eventsToPublish);
            // Publish the custom events
            if (!eventsToPublish.isEmpty()) {
                EventBus.publish(eventsToPublish);
                ErrorLogger.logError('Events','Trigger', 'platformEventsTriggerHelper' , 'captureAndPublishChangesforBTMemo','', JSON.serialize(eventsToPublish),null, null);
            }
        }catch(exception e){
            
            //ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'captureAndPublishChangesforBTMemo', '',null, e, null);
        }
        
    }
    
    /* Method Name: captureAndPublishChangesforSales
* Description: The list of records and their oldmap values. updated via trigger are passed as parameters to this method. The method does the following things namely:
* Retreive all Sales Order fields and their values in a Map - Map<Id, Map<String, Object>>  orderFieldsMap
* Retreive all ORder Item (child to Sales Order Object) fields that were associated with a Sales Order on trigger insert operation, it checks for null values and if not null, only then adds it to the Map - Map<Id, Map<String, Object>> orderItemFieldsMap
* There is a validation check to confirm if the record is not updated by integration user, if it is then we do not want to send this message to AWS event bridge, 
* because the record is likely updated by integration team in the first place
* Finally, it will create a platform event for every record that has been triggered (bulkified) and then published to AWS event bridge.
* */
    public static void captureAndPublishChangesforSales(List<Order> newRecords, Map<Id, Order> oldMap) {
        try{
            // get records to process
            List<ServiceResource> ServiceResourceRecords = new List<ServiceResource>();
            Id integrationUserId = getIntegegrationUserId();
            List<Order> orders = new List<Order>();
            for (Order rec : newRecords) {
                if (rec.LastModifiedById != integrationUserId
                    && rec.Status == 'Activated'
                    && oldMap.get(rec.Id).Status != 'Activated'
                ) {
                    orders.add(rec);
                }
            }
            if (orders.isEmpty()) return;

            // Retrieve OrderItem records related to updated Orders
            List<Schema.SObjectField> orderItemFields = getSchemaFieldInfo('OrderItem');
            List<String> itemFieldStrings = new List<String>();
            for (Schema.SObjectField field : orderItemFields) {
                itemFieldStrings.add(String.valueOf(field));
            }
            itemFieldStrings.add('Product2.Product_Category__c');
            String queryString = String.format(
                'SELECT {0} FROM OrderItem WHERE OrderId IN :orders', new String[]{String.join(itemFieldStrings, ',')}
            );
            Map<Id, List<OrderItem>> orderToOrderItemsMap = new Map<Id, List<OrderItem>>();
            for (OrderItem item : Database.query(queryString)) {
                if (!orderToOrderItemsMap.containsKey(item.OrderId)) {
                    orderToOrderItemsMap.put(item.OrderId, new List<OrderItem>());
                }
                orderToOrderItemsMap.get(item.OrderId).add(item);
            }

            // get related records
            List<Id> userIds = new List<Id>();
            List<Id> accountIds = new List<Id>();
            List<Id> locationIds = new List<Id>();
            for (Order rec : orders) {
                userIds.add(rec.LastModifiedById);
                accountIds.add(rec.Patient_Inventory_Is_For__c);
                if (rec.Who_is_the_Inventory_for__c == 'PSR') {
                    //locationIds.add(rec.PSR_Location_Inventory_Is_For__c);
                }
            }
            Map<Id, User> userMap = new Map<Id, User>([SELECT Id, Name FROM User WHERE Id IN :userIds]);
            Map<Id, Account> accountMap = new Map<Id, Account>([
                SELECT Id, ZOLL_Patient_Id__c, ZNumber__c, WorkstationPatientID__c, Name
                FROM Account
                WHERE Id IN :accountIds
            ]);
            Map<Id, Id> mapUserServiceResourceIdLocationId = new Map<Id, Id>() ;
            Map<Id, ServiceResource> serviceResourceByLocId = new Map<Id, ServiceResource>();
            if (!locationIds.isEmpty()) {
                for (ServiceResource sr : [
                    SELECT Id, LocationId, Name, RelatedRecordId, ZollResourceId__c
                    FROM ServiceResource
                    WHERE LocationId IN :locationIds
                    ORDER BY LastModifiedDate
                ]) {
                    serviceResourceByLocId.put(sr.LocationId, sr);
                    mapUserServiceResourceIdLocationId.put(sr.LocationId,sr.Id);
                    ServiceResourceRecords.add(sr);
                }
            }
            Map<Id, Object> changedFieldsRelatedMap = new Map<Id, Object>() ;
            System.debug('==ServiceResourceRecords=='+ServiceResourceRecords);
            changedFieldsRelatedMap = getServiceResourceChildRecords(ServiceResourceRecords);

            System.debug('==changedFieldsRelatedMap=='+changedFieldsRelatedMap);
            Map<Id, Id> mapOrderServiceResource = new Map<Id, Id>() ;
            for (Order rec : orders) {
                /*if(mapUserServiceResourceIdLocationId.containsKey(rec.PSR_Location_Inventory_Is_For__c)){
                    mapOrderServiceResource.put(rec.Id,mapUserServiceResourceIdLocationId.get(rec.PSR_Location_Inventory_Is_For__c));
                } */
            }
            System.debug('==mapOrderServiceResource=='+mapOrderServiceResource);
            
            
            // logic to process Order and OrderItem records
            List<Schema.SObjectField> orderFields = getSchemaFieldInfo('Order');
            List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
            for (Order rec : orders) {
                // Process updated Order record
                Map<String, Object> orderChangedFields = new Map<String, Object>();
                for (Schema.SObjectField field : orderFields) {
                    String fieldName = String.valueOf(field);
                    if (rec.get(fieldName) !=null) {
                        orderChangedFields.put(fieldName, rec.get(fieldName));
                    }
                }
                Account acc = accountMap.get(rec.Patient_Inventory_Is_For__c);
                orderChangedFields.put('LegacySystemID', rec.Type == 'LifeVest' ? acc?.ZNumber__c : acc?.WorkstationPatientID__c);

                String otsName;
                switch on rec.Who_is_the_Inventory_for__c {
                    when 'PSR' {
                        //ServiceResource sr = serviceResourceByLocId.get(rec.PSR_Location_Inventory_Is_For__c);
                        //orderChangedFields.put('SalesforceCustomerID', rec.PSR_Location_Inventory_Is_For__c);
                        orderChangedFields.put('OTSGroupCode', '700');
                        //orderChangedFields.put('ZollPatientId', sr?.ZollResourceId__c);
                        //otsName = sr?.Name;
                    }
                    when 'Depot' {
                        orderChangedFields.put('SalesforceCustomerID', rec.Depot_to_send_inventory_to__c);
                        orderChangedFields.put('OTSGroupCode', '800');
                        orderChangedFields.put('ZollPatientId', acc?.ZOLL_Patient_Id__c);
                        otsName = acc?.Name;
                    }
                    when else {
                        orderChangedFields.put('SalesforceCustomerID', rec.AccountId);
                        orderChangedFields.put('OTSGroupCode', '900');
                        orderChangedFields.put('ZollPatientId', acc?.ZOLL_Patient_Id__c);
                        otsName = acc?.Name;
                    }
                }
                orderChangedFields.put('OTSName', rec.Shipping_Address_Override__c == true ? rec.Attention_To__c : otsName);

                // Retrieve related OrderItem records using the map
                Map<Id, Map<String, Object>> orderItemFieldsMap = new Map<Id, Map<String, Object>>() ;
                List<OrderItem> relatedOrderItems = orderToOrderItemsMap.get(rec.Id);
                if (relatedOrderItems != null) {
                    for (OrderItem orderItem : relatedOrderItems) {
                        Map<String, Object> orderItemchangedFields = new Map<String, Object>();
                        for (String fieldName : itemFieldStrings) {
                            if (fieldName == 'Product2.Product_Category__c') {
                                orderItemchangedFields.put(fieldName, orderItem.Product2?.Product_Category__c);
                            } else if (orderItem.get(fieldName) !=null) {
                                orderItemchangedFields.put(fieldName, orderItem.get(fieldName));
                            }
                        }
                        orderItemFieldsMap.put(orderItem.Id,orderItemchangedFields);
                    }
                }
                orderChangedFields.put('OrderItems',orderItemFieldsMap.values());

                SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
                customEvent.Object_Type__c = 'Order';
                customEvent.Event_Type__c = 'Sales Order Update event';
                customEvent.RecordId__c = rec.Id;
                customEvent.LastModifiedByID__c = rec.LastModifiedById;
                customEvent.LastModifiedByUser__c = userMap.get(rec.LastModifiedById).Name;
                customEvent.ChangedFields__c = JSON.serialize(orderChangedFields);
                customEvent.RelatedRecordDetails__c = changedFieldsRelatedMap.get(mapOrderServiceResource.get(rec.Id))!=null? JSON.serialize(changedFieldsRelatedMap.get(mapOrderServiceResource.get(rec.Id))): null;
                eventsToPublish.add(customEvent);
            }
            // Publish the custom events
            System.debug(eventsToPublish);
            if (!eventsToPublish.isEmpty()) {
                EventBus.publish(eventsToPublish);
                ErrorLogger.logError('Events' ,'Trigger', 'platformEventsTriggerHelper' , 'captureAndPublishChangesforSales','', JSON.serialize(eventsToPublish), null, null);
            }
        }catch(Exception e){
            System.debug('ERROR!!');
            System.debug(e.getMessage());
            ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'captureAndPublishChangesforSales', '',null, e, null);
        }
    }
    
    /* Method Name: captureEOUChanges
* Description: The objectname, records updated via trigger are passed as parameters to this method. The method does the following things namely:
* Retreive all the external ID fields and their values in a Map - Map<Id, Map<String, object>> externalFieldsMap
* Retreive specific End of use (EOU) fields that were edited on trigger update operation, it checks for null values and if not null, only then adds it to the Map - Map<Id, Map<String, object>> changedFieldsMap
* There is a validation check to confirm if the record is not updated by integration user, if it is then we do not want to send this message to AWS event bridge, 
* because the record is likely updated by integration team in the first place
* Finally, it will create a platform event for every record that has been triggered (bulkified) and then published to AWS event bridge.
* */
    public static void captureEOUChanges(String objectName, List<sObject> newRecords, Map<Id, sObject> oldRecordMap) {
        try{
            List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
            sObject oldRecord;
            Map<String, Object> changedFields = new Map<String, Object>();
            Map<String, Object> externalFields = new Map<String, Object>();  
            Map<Id,Id> oldAccountIdMap = new Map<Id,Id>();
            Map<sObject,sObject> MapAccountOldNew = new Map<sObject,sObject> ();
            Map<Id, Map<String, object>> changedFieldsMap = new Map<Id, Map<String, object>>() ;
            Map<Id, Map<String, object>> externalFieldsMap = new Map<Id, Map<String, object>>() ;
            Set<Id> AcctIds = new Set<Id>();
            Map<Id,Account> mapAccts = new Map<Id,Account>();
            Map<String, EOU_Reason_Mappings__mdt > mapEOU = EOU_Reason_Mappings__mdt.getAll();
            Map<String, String> mapEOUKeyValue = new Map<String, String>();
            for(String keySetString : mapEOU.keySet()){
                mapEOUKeyValue.put(mapEOU.get(keySetString).Description__c, mapEOU.get(keySetString).Value__c);
            }
            for (sObject updatedAccount : newRecords) {
                oldAccountIdMap.put(updatedAccount.Id,oldRecordMap.get(updatedAccount.Id).Id);
                MapAccountOldNew.put(updatedAccount,oldRecordMap.get(updatedAccount.id));
                AcctIds.add((Id)updatedAccount.get('AccountId'));
            }
            map<sObject, Boolean> mapUserOrder = new map<sObject, Boolean>();
            id integrationUserId = getIntegegrationUserId();
            for(Account objAcc: [Select id, HNumber__c , SNumber__c ,ZNumber__c ,MNumber__c from Account where Id in:AcctIds]){
                mapAccts.put(objAcc.id,objAcc);
            }
            for(sObject obj: newRecords){
                if(obj.get('LastModifiedbyId') == integrationUserId){
                    mapUserOrder.put(obj,true);
                }else{
                    mapUserOrder.put(obj,false);
                }
            }
            System.debug('oldAccountIdMap=' + oldAccountIdMap);
            System.debug('MapAccountOldNew=' + MapAccountOldNew);
            changedFieldsMap = getChangedFields(objectName, MapAccountOldNew);
            externalFieldsMap = getExternalFields(objectName,newRecords);
            Set<Id> UserIds = new Set<Id>();
            Map<Id,String> userIdMap = new Map<Id,String>();
            for (sObject updatedRecord : newRecords) {
                UserIds.add((Id)updatedRecord.get('LastModifiedbyId'));
            }
            List<user> listusers = new List<user>();
            listusers = [Select id, name from user where Id in: UserIds];
            for(user objuser: listusers){
                userIdMap.put(objuser.Id,objuser.Name);
            }
            for (sObject updatedRecord : newRecords) {
                if(mapUserOrder!=null || mapUserOrder.get(updatedRecord) == false){
                    map<String,Object> mapEOUUpdates = new map<String,Object>();
                    mapEOUUpdates.put('WorkstationPatientID',updatedRecord.get('WorkstationPatientID__c'));
                    mapEOUUpdates.put('WorkstationOrderID',updatedRecord.get('WorkstationOrderID__c'));
                    mapEOUUpdates.put('BrightreePTKey',updatedRecord.get('BrightreePTKey__c'));
                    mapEOUUpdates.put('EOU Date',updatedRecord.get('End_of_Use_Date__c'));
                    mapEOUUpdates.put('EOU Log Date',updatedRecord.get('End_of_Use_Log_Date__c'));
                    mapEOUUpdates.put('EOU Reason',mapEOUKeyValue.get((String)updatedRecord.get('Specific_End_Of_Use_Reason__c')));
                    System.debug('--EOU Reason--->'+mapEOUKeyValue.get((String)updatedRecord.get('Specific_End_Of_Use_Reason__c')));
                    mapEOUUpdates.put('Service Type',updatedRecord.get('Service_Type__c'));
                    mapEOUUpdates.put('BrightreeLVKey',updatedRecord.get('BrightreePTKeyLV__c'));
                    mapEOUUpdates.put('Days Remaining',updatedRecord.get('Days_Remaining__c') );
                    mapEOUUpdates.put('Brightree Sales Order Id',updatedRecord.get('BrightreeSalesOrderID__c') );
                    mapEOUUpdates.put('Hnumber',mapAccts.get((Id)updatedRecord.get('AccountId')).HNumber__c );
                    mapEOUUpdates.put('Snumber',mapAccts.get((Id)updatedRecord.get('AccountId')).Snumber__c );
                    mapEOUUpdates.put('Znumber',mapAccts.get((Id)updatedRecord.get('AccountId')).Znumber__c );
                    mapEOUUpdates.put('Mnumber',mapAccts.get((Id)updatedRecord.get('AccountId')).Mnumber__c );
                    
                    
                    oldRecord = oldRecordMap.get(updatedRecord.Id);
                    changedFields = changedFieldsMap.get(updatedRecord.id);
                    externalFields = externalFieldsMap.get(updatedRecord.id);
                    System.debug('==changedFields==' + changedFields); 
                    system.debug('==externalFields=='+externalFields);
                    // If there are changes, create a CustomAccountChangeEvent and populate fields
                    if (!changedFields.isEmpty()) {
                        SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
                        customEvent.Object_Type__c = ObjectName;
                        customEvent.Event_Type__c = JSON.serialize(updatedRecord.get('Service_Type__c')).contains('LifeVest')?'Lifevest Update':'CDx Update';
                        customEvent.RecordId__c = updatedRecord.Id;
                        customEvent.EOUUpdates__c = JSON.serialize(mapEOUUpdates);
                        customEvent.LastModifiedByID__c = (String)updatedRecord.get('LastModifiedbyId');
                        customEvent.LastModifiedByUser__c = userIdMap.get((Id)updatedRecord.get('LastModifiedbyId'));
                        customEvent.RecordTypeId__c = (String)updatedRecord.get('RecordTypeId');
                        customEvent.ChangedFields__c = JSON.serialize(changedFields); 
                        customEvent.External_Ids__c = JSON.serialize(externalFields);                
                        eventsToPublish.add(customEvent);
                    }
                }
                system.debug('==eventsToPublish=='+eventsToPublish);
                // Publish the custom events
                if (!eventsToPublish.isEmpty()) {
                    EventBus.publish(eventsToPublish);
                    ErrorLogger.logError('Events' ,'Trigger', 'platformEventsTriggerHelper' , 'captureEOUChanges','', JSON.serialize(eventsToPublish), null, null);
                }
            }
        }catch(exception e){
            //ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'captureEOUChanges', '',null, e, null);
        }
        
    }
    //By FJ to send details to BT when Able to Dispense Allowed? is true
    public static void captureDispenseAllowed(List<Case> newRecords,Map<Id,Case> oldRecordMap){
        try{
            Map<String,object> mapStrVsObject = new Map<String,object>();
            Map<String,String> mapPreAuth = new Map<String,String>();
            List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
            set<Id> purchasePlanId = new set<Id>();
            set<ID> setOfAccId = new set<Id>();
            String lifeVestRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByName().get('LifeVest CCR').getRecordTypeId();
            for(Case objCase : newRecords){
                //  if(String.isNotBlank(objCase.Dispensing_Decision__c) && objCase.Dispensing_Decision__c.equalsIgnoreCase('Able to Dispense') && oldRecordMap != null && oldRecordMap.get(objCase.Id).Dispensing_Decision__c != 'Able to Dispense'){
                if(objCase.RecordTypeId==lifeVestRecordTypeID){
                    mapStrVsObject.put('WIP State',objCase.WIP_State__c);
                    mapStrVsObject.put('KX Review Required',objCase.WIP_State__c == '30 KX Review - KX' ? 'Yes (default)' : 'No');
                    mapStrVsObject.put('Rev Rec Indicator',objCase.RRI__c);
                    mapStrVsObject.put('F2F Expiration Date',objCase.Authorization_Expiration_Date__c);
                    mapStrVsObject.put('Auth Status',objCase.AuthorizationStatus__c);
                    if(String.isNotBlank(objCase.Purchaser_Plan__c)){
                        purchasePlanId.add(objCase.Purchaser_Plan__c);
                    }
                    setOfAccId.add(objCase.AccountId ?? objCase.AccountId);
                }
            }
            Map<ID,PurchaserPlan> mapPurchasePlan = new Map<Id,PurchaserPlan>([Select Id, Name,LOA_Amount__c,LOA_End_Date__c,LOA_Fully_Executed__c,LOA_Fully_Executed_Commercial__c,LOA_Received__c,LOA_Received_Commercial__c,LOA_Requested__c,LOA_Required__c,LOA_Required_Commercial__c,LOA_Start_Date__c From PurchaserPlan Where ID IN:purchasePlanId]);
            Map<Id,Account> mapIdVsCaseParent = new Map<Id,Account>([Select Id,(Select Id,Plan_Coverage_Type__c From MemberPlans Where PrimarySecondaryTertiary ='Primary' AND Plan_Coverage_Type__c !='Medicare Replacement' Limit 1) From Account Where ID IN: setOfAccId]);
            for(CarePreauth objCareAuth : [Select Order__c,Name,Authorization_Outcome_Decision__c FROM CarePreauth WHERE Order__c IN:newRecords]){
                mapPreAuth.put(objCareAuth.Name,objCareAuth.Authorization_Outcome_Decision__c);
            }
            
            if(!mapPreAuth.isEmpty()){
                mapStrVsObject.put('Auth Decision',mapPreAuth);
            }
            for(Case objCase : newRecords){
                if(!mapPurchasePlan.isEmpty() && mapPurchasePlan.containsKey(objCase.Purchaser_Plan__c)){
                    mapStrVsObject.put('LOA',mapPurchasePlan.get(objCase.Purchaser_Plan__c));
                }
                if(!mapIdVsCaseParent.isEmpty() && mapIdVsCaseParent.containsKey(objCase.AccountId) && objCase.WIP_State__c == '01 Initial Intake' && mapIdVsCaseParent.get(objCase.AccountId).MemberPlans.size() == 1 ){
                    mapStrVsObject.put('Log CMN','Logged');
                }else{
                    mapStrVsObject.put('Log CMN','Not Logged');
                }
                SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
                customEvent.Object_Type__c = 'Case';
                customEvent.Event_Type__c = 'Send By FJ';
                customEvent.RecordId__c = objCase.Id;
                customEvent.LastModifiedByID__c = (String)objCase.get('LastModifiedbyId');
                customEvent.RecordTypeId__c = (String)objCase.get('RecordTypeId');
                customEvent.ChangedFields__c = JSON.serialize(mapStrVsObject);
                eventsToPublish.add(customEvent);
            }
            if (!eventsToPublish.isEmpty()) {
                EventBus.publish(eventsToPublish);
                System.debug('>>>>>>>event published'+eventsToPublish);
                ErrorLogger.logError('Events' ,'Trigger', 'platformEventsTriggerHelper' , 'captureDispenseAllowed','',  JSON.serialize(eventsToPublish), null, null);
            }
            System.debug('>>>>>>>>mapStrVsObject'+mapStrVsObject);
        }catch(Exception ex){
            System.debug('>>>>exception '+ex);
        }
    }
    
    //   By FJ
    public static void captureAndPublishChangesforBrightTree(List<Case> newRecords, Map<Id, Case> oldRecordMap) {
        
        try{
            List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
            Set<Id> caseIds= new Set<Id>();
            Set<Id> conIds= new Set<Id>();
            caseWrapperClass objWrapper = new caseWrapperClass();
            List<caseWrapperClass> ListWrapper= new List<caseWrapperClass>();
            Map<Id,List<caseWrapperClass>> mapWrapper = new Map<Id,List<caseWrapperClass>> ();
            caseTriggerHelper cthobj= new caseTriggerHelper();
            Map<String,Object> fieldValues=new Map<String,Object>();
            Map<id,id> mapcaseAccountIds = new Map<id,id>();
            Map<id,List<ContactPointAddress>> mapAccountAddress = new Map<id,List<ContactPointAddress>>();
            Map<id,List<ContactContactRelation>> mapContactRelation = new Map<id,List<ContactContactRelation>>();
            Map<id,List<Memberplan>> mapAccountMemberPlan = new Map<id,List<Memberplan>>();
            String strRequest;
            Map<String,String> EnumRecords=new Map<String,String>();
            
            for(Enum_Metadata__mdt enumValues :[SELECT MasterLabel,Enum_Value__c, Salesforce_Field__c, Salesforce_Key__c   FROM Enum_Metadata__mdt]){
                EnumRecords.put(enumValues.Salesforce_Key__c,enumValues.Enum_Value__c);
            }
            
            for (Case csRec : newRecords) {
                caseIds.add(csRec.Id);
                conIds.add(csRec.Prescribing_Physician__c);
                mapcaseAccountIds.put(csRec.AccountId,csRec.id);
                system.debug('rec--'+caseIds);
            }
            for(MemberPlan objMP: [select id,MemberId, PrimarySecondaryTertiary,HCNMemberId__c,GroupNumber,RelationshipToSubscriber,EffectiveFrom,Subscriber_Name__c,Coverage_Sheet_Type__c,Status,
                                   Plan.In_Network_Pay_Percentage__c,Plan.Brightree_Payer_Id_CDx__c,Plan.BT_LV_Payer_Id__c,Plan.Auth_Req_d__c from Memberplan where MemberId in:mapcaseAccountIds.keyset() AND Status='Active']){
                if(objMP!=null){
                if(!mapAccountMemberPlan.containsKey(objMP.MemberId)){
                    mapAccountMemberPlan.put(objMP.MemberId,new List<MemberPlan>());
                } 
                mapAccountMemberPlan.get(objMP.MemberId).add(objMP);
                }
            }            
            Map<id,Account> mapAccounts = new map<id,Account>([
                SELECT Id,FirstName,MiddleName,LastName,PersonBirthdate,Payer_Status__c,BrightreePTKey__c,FRS_Plan__c,
                    FRS_Plan__r.In_Network_Pay_Percentage__c,FRS_Plan__r.BT_Id__c,Sex__c,FRS_Plan__r.Auth_Req_d__c,FRS_Plan__r.BT_LV_Payer_Id__c,
                    FRS_Plan__r.Brightree_Payer_Id_CDx__c, ZNumber__c, SNumber__c, MNumber__c, HNumber__c,PersonContactId, WorkstationPatientID__c
                FROM Account 
                WHERE Id=:mapcaseAccountIds.keyset()]);            
            for(ContactPointAddress cca: [Select id, Address ,IsPrimary, ParentId ,AddressType,IsDefault from ContactPointAddress where parentid in:mapcaseAccountIds.keyset() and IsDefault = true ]){
                 if(cca!=null){
                      System.debug('cca--'+cca);
                if(!mapAccountAddress.containsKey(cca.ParentId)){
                    mapAccountAddress.put(cca.ParentId,new List<ContactPointAddress>());
                } 
                mapAccountAddress.get(cca.ParentId).add(cca);
            }
            }
            for(ContactContactRelation ccr:[SELECT Id,RelatedContactId,RelatedContact.FirstName,RelatedContact.LastName,Emergency_Contact__c FROM ContactContactRelation WHERE Emergency_Contact__c=true LIMIT 1]){
                 if(ccr!=null){
                     System.debug('ccr--'+ccr);
                if(!mapContactRelation.containsKey(ccr.RelatedContactId)){
                    mapContactRelation.put(ccr.RelatedContactId,new List<ContactContactRelation>());
                } 
                mapContactRelation.get(ccr.RelatedContactId).add(ccr);
            }
            } 
            Map<id,List<Order>> mapOrders = new Map<id,List<Order>>();
            Map<id,List<Order>> mapOrdersId = new Map<id,List<Order>>();
            Map<id,List<HealthCondition>> mapCareDiagnosis = new Map<id,List<HealthCondition>>();
            Map<id,List<Account>> mapAccount = new Map<id,List<Account>>();
            Map<id,List<Contact>> mapContact = new Map<id,List<Contact>>();
            Map<id,List<OrderItem>> mapOrderItem = new Map<id,List<OrderItem>>();
            Map<String,object> mapStrVsObject = new Map<String,object>();
            Map<String,String> mapPreAuth = new Map<String,String>();
            set<Id> purchasePlanId = new set<Id>();
            set<ID> setOfAccId = new set<Id>();
            String lifeVestRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByName().get('LifeVest CCR').getRecordTypeId();
            List<Task> sendToBillingTasks = new List<Task>();
            for (Order odr : [SELECT Id, Order__c,Delivery_Date_On_or_Before__c,EndDate,Reason_Code__c,AccountId,Type,Order__r.Prescribing_Physician__r.FirstName,Department__c,WIP_Status__c,
                              Downcode_Reason__c,
                              Order__r.Prescribing_Physician__r.MiddleName,Order__r.Prescribing_Physician__r.LastName,Order__r.Prescribing_Physician__r.MailingAddress,
                              Order__r.Prescribing_Physician__r.MailingStreet,Order__r.Prescribing_Physician__r.MailingCountry,Order__r.Prescribing_Physician__r.MailingCity,
                              Order__r.Prescribing_Physician__r.MailingPostalCode,Order__r.Prescribing_Physician__r.MailingState,Order__r.Prescribing_Physician__r.NPI__c,Order__r.Prescribing_Physician__r.Phone,
                              Order__r.Prescribing_Physician__r.Fax FROM Order WHERE Order__c IN :caseIds]){
                                  if (!mapOrders.containsKey(odr.Order__c)) {
                                      mapOrders.put(odr.Order__c, new List<Order>());
                                      mapOrdersId.put(odr.Id,new List<Order>());
                                  }
                                  mapOrders.get(odr.Order__c).add(odr);
                              } 
            for(HealthCondition chRec:[SELECT Id,Order__c,Code_Set_Code__c,HealthCondition.Code_Set__r.Name,HealthCondition.Code_Set__r.CodeDescription FROM HealthCondition WHERE Order__c IN :caseIds]){
               if(chRec!=null){
                   System.debug('chRec--'+chRec);
                if (!mapCareDiagnosis.containsKey(chRec.Order__c)) {
                    mapCareDiagnosis.put(chRec.Order__c, new List<HealthCondition>());
                     System.debug('mapCareDiagnosis--'+mapCareDiagnosis);
                }
                mapCareDiagnosis.get(chRec.Order__c).add(chRec);
            }
            }
            Map<Id,CarePreauth> mapCareAuth=new Map<Id,CarePreauth>();
            for(CarePreauth cpRec:[SELECT Id,Reason_for_Denial_Withdrawal__c,Order__c,Start_Date_of_Authorization__c ,End_Date_of_Authorization__c,Authorization_Reference_Number__c,Authorization_Outcome_Decision__c FROM CarePreauth WHERE Order__c =:caseIds]){
               if(cpRec!=null){
                    System.debug('cpRec--'+cpRec);
                if (!mapCareAuth.containsKey(cpRec.Order__c)){
                    mapCareAuth.put(cpRec.Order__c,cpRec);
                }
            }
            }
            for(Contact ct:[SELECT Id,FirstName,MiddleName,LastName,MailingAddress,MailingStreet,MailingCountry,MailingCity,MailingPostalCode,MailingStateCode,
                            MailingState,NPI__c,Phone,Fax FROM Contact WHERE Id=:conIds limit 1]){
                                if(ct!=null){
                                    System.debug('ct--'+ct);
                                if (!mapContact.containsKey(ct.Id)) {
                                    mapContact.put(ct.Id, new List<Contact>());
                                }
                                mapContact.get(ct.Id).add(ct);
                            }
                            }
         /*   for(OrderItem otRec:[SELECT Id,Quantity,Product2.Name,Product2.ProductCode,OrderId,Service_Type__c FROM OrderItem WHERE OrderId=:mapOrdersId.keySet()]){
               if(otRec!=null){
                    System.debug('otRec--'+otRec);
                if(!mapOrderItem.containsKey(otRec.OrderId)){
                    mapOrderItem.put(otRec.OrderId,new List<OrderItem>());
                } 
                mapOrderItem.get(otRec.OrderId).add(otRec);
            }
            }*/
            // Map<ID,PurchaserPlan> mapPurchasePlan = new Map<Id,PurchaserPlan>([Select LOA_Required__c From PurchaserPlan Where ID IN:purchasePlanId]);
            //    Map<Id,Account> mapIdVsCaseParent = new Map<Id,Account>([Select Id,(Select Id,Plan_Coverage_Type__c From MemberPlans Where PrimarySecondaryTertiary ='Primary' AND Plan_Coverage_Type__c !='Medicare Replacement' Limit 1) From Account Where ID IN: setOfAccId]);
             //   List<CarePreauth> careAuthList=[Select Order__c,Name,Authorization_Outcome_Decision__c FROM CarePreauth WHERE Order__c IN:caseIds];
                
            for (Case csRec : newRecords) { 
                objWrapper = new caseWrapperClass();
                System.debug('case--'+csRec);
                if(csRec.RecordTypeName__c=='Order'){
                     objWrapper.orderType='1';
                }
                else if(csRec.RecordTypeName__c=='ReOrder'){
                     objWrapper.orderType='3';
                }
                // objWrapper.heightField='0';
                //objWrapper.SalesforceCaseID=String.valueOf(csRec.Id);
                    //  if(String.isNotBlank(objCase.Dispensing_Decision__c) && objCase.Dispensing_Decision__c.equalsIgnoreCase('Able to Dispense') && oldRecordMap != null && oldRecordMap.get(objCase.Id).Dispensing_Decision__c != 'Able to Dispense'){
                   if(csRec.Service_Type__c=='LifeVest'){
                        mapStrVsObject.put('WIP State',csRec.WIP_State__c);
                        mapStrVsObject.put('KX Review Required',csRec.WIP_State__c == '30 KX Review - KX' ? 'Yes (default)' : 'No');
                        mapStrVsObject.put('Rev Rec Indicator',csRec.RRI__c);
                        mapStrVsObject.put('F2F Expiration Date',csRec.Authorization_Expiration_Date__c);
                        mapStrVsObject.put('Auth Status',csRec.AuthorizationStatus__c);
                     mapStrVsObject.put('Dispensing Decision',csRec.Dispensing_Decision__c);
                        if(String.isNotBlank(csRec.Purchaser_Plan__c)){
                            purchasePlanId.add(csRec.Purchaser_Plan__c);
                        }
                        setOfAccId.add(csRec.AccountId ?? csRec.AccountId);
                  }
           //}
                 
           /*    Map<ID,PurchaserPlan> mapPurchasePlan = new Map<Id,PurchaserPlan>([Select LOA_Required__c From PurchaserPlan Where ID IN:purchasePlanId]);
            System.debug('mapPurchasePlan--'+mapPurchasePlan);
            Map<Id,Account> mapIdVsCaseParent = new Map<Id,Account>([Select Id,(Select Id,Plan_Coverage_Type__c From MemberPlans Where PrimarySecondaryTertiary ='Primary' AND Plan_Coverage_Type__c !='Medicare Replacement' Limit 1) From Account Where ID IN: setOfAccId]);
               System.debug('mapIdVsCaseParent--'+mapIdVsCaseParent);
            List<CarePreauth> careAuthList=[Select Order__c,Name,Authorization_Outcome_Decision__c FROM CarePreauth WHERE Order__c IN:caseIds];
            System.debug('careAuthList--'+careAuthList);
                if(!careAuthList.isEmpty()){
                    for(CarePreauth objCareAuth:careAuthList){
                        if(objCareAuth!=null){
                    System.debug('objCareAuth---'+objCareAuth);
                    mapPreAuth.put(objCareAuth.Name,objCareAuth.Authorization_Outcome_Decision__c);
                        }
                }
                }
                if(!mapPreAuth.isEmpty()){
                    mapStrVsObject.put('Auth Decision',mapPreAuth);
                }
                for(Case objCase : newRecords){
                  if(objCase.Service_Type__c=='LifeVest'){
                    if(!mapPurchasePlan.isEmpty() && mapPurchasePlan.containsKey(objCase.Purchaser_Plan__c)){
                        mapStrVsObject.put('LOA',mapPurchasePlan.get(objCase.Purchaser_Plan__c));
                    }
                    if(!mapIdVsCaseParent.isEmpty() && mapIdVsCaseParent.containsKey(objCase.AccountId) && objCase.WIP_State__c == '01 Initial Intake' && mapIdVsCaseParent.get(objCase.AccountId).MemberPlans.size() == 1 ){
                        mapStrVsObject.put('Log CMN','Logged');
                    }else{
                        mapStrVsObject.put('Log CMN','Not Logged');
                    }
                }
               }*/

           // for (Case csRec : newRecords) { 
         //  System.debug('mapAccountAddress---'+mapAccountAddress);
               if(!mapAccountAddress.isEmpty()){
                    System.debug('mapAccountAddress--'+mapAccountAddress);
                if(mapAccountAddress.get(csRec.AccountId)!=null){
                     Address BillingAddress, DeliverAddress;
                    for(ContactPointAddress cca: mapAccountAddress.get(csRec.AccountId)){
                        System.debug('cca---'+cca);
                        if(cca.IsDefault){
                        if(cca.AddressType == 'Billing'){
                            BillingAddress = cca.Address;
                        }else if(cca.AddressType == 'Shipping'){
                            DeliverAddress = cca.Address;
                        }
                    }
                    }
                    if(BillingAddress!=null){
                    objWrapper.billingAddressFieldAddressLine1Field = BillingAddress.getStreet();
                    objWrapper.billingAddressFieldCityField=BillingAddress.getCity();
                    objWrapper.billingAddressFieldPostalCodeField=BillingAddress.getPostalCode();
                    objWrapper.billingAddressFieldStateField=BillingAddress.getState();
                    }
                     if(DeliverAddress!=null){
                    objWrapper.deliveryAddressFieldAddressLine1Field=DeliverAddress.getStreet();//DeliverAddress.getStreet();
                    objWrapper.deliveryAddressFieldCityField=DeliverAddress.getCity();//DeliverAddress.getCity();
                    objWrapper.deliveryAddressFieldPostalCodeField=DeliverAddress.getPostalCode();//DeliverAddress.getPostalCode();
                    objWrapper.deliveryAddressFieldStateField=DeliverAddress.getState();//DeliverAddress.getState();
                     }
                }
                }
                if(!mapContactRelation.isEmpty()){
                if(mapContactRelation.get(csRec.ContactId)!=null){
                    System.debug('mapContactRelation---'+mapContactRelation);
                    for(ContactContactRelation ccr:mapContactRelation.get(csRec.ContactId)){
                        objWrapper.emergencyFieldFirstNameField=ccr.RelatedContact.FirstName;
                        objWrapper.emergencyFieldLastNameField=ccr.RelatedContact.LastName;
                    }
                }
                }
                // objWrapper.infectiousConditionField=false;
                if(!mapOrders.isEmpty()){
                for(Order OrRec:mapOrders.get(csRec.Id)){
                    objWrapper.accountGroupFieldIDField=OrRec.Department__c==null?system.label.accountGroupFieldIDFieldTrue:system.label.accountGroupFieldIDFieldFalse ;
                }
                }
                objWrapper.PatientFieldAccountGroupFieldIDField='3';
                // objWrapper.placeOfServiceFieldIDField='30';
                System.debug('sample----'+mapAccountMemberPlan.get(csRec.AccountId));
                if(!mapAccountMemberPlan.isEmpty()){
                    for(MemberPlan mpRec:mapAccountMemberPlan.get(csRec.AccountId)){
                        if(mpRec.PrimarySecondaryTertiary=='Primary'){
                            if(mpRec.Coverage_Sheet_Type__c=='MediCare'){
                    objWrapper.placeOfServiceFieldIDField=EnumRecords.get('Independent Laboratory')!=null?EnumRecords.get('Independent Laboratory'):null;
                }
                else{
                    objWrapper.placeOfServiceFieldIDField=EnumRecords.get('Home')!=null?EnumRecords.get('Home'):null;
                }
                    }
                }
                }
               // objWrapper.employmentStatusField='0';
                objWrapper.hardshipDiscountPctField='0';
                objWrapper.isHardshipField=false;
                objWrapper.AuthRequired = csRec.AuthorizationRequired__c;
                if(csRec.Prescribing_Physician__c!=null){
                    if(mapContact.get(csRec.Prescribing_Physician__c)!=null){
                        for(Contact ct:mapContact.get(csRec.Prescribing_Physician__c)){
                            System.debug('related physician--'+ct);
                            caseWrapperClass.orderingDoctor objorderingDoctor = new caseWrapperClass.orderingDoctor();
                            objorderingDoctor.firstField=ct.FirstName!=null?ct.FirstName:null;
                            objorderingDoctor.middleField=ct.MiddleName!=null?ct.MiddleName:null;
                            objorderingDoctor.lastField=ct.LastName!=null?ct.LastName:null;
                            objorderingDoctor.addressLine1Field=String.valueOf(ct.MailingStreet)!=null?String.valueOf(ct.MailingStreet):null;
                            objorderingDoctor.addressLine2Field=String.valueOf(ct.MailingStateCode)!=null?String.valueOf(ct.MailingStateCode):null;
                            objorderingDoctor.addressLine3Field=String.valueOf(ct.MailingCountry)!=null?String.valueOf(ct.MailingCountry):null;
                            objorderingDoctor.cityField=String.valueOf(ct.MailingCity)!=null?String.valueOf(ct.MailingCity):null;
                            objorderingDoctor.postalCodeField=String.valueOf(ct.MailingPostalCode)!=null?String.valueOf(ct.MailingPostalCode):null;
                            objorderingDoctor.stateField=String.valueOf(ct.MailingState)!=null?String.valueOf(ct.MailingState):null;
                            objorderingDoctor.npiField=ct.NPI__c!=null?ct.NPI__c:null;
                            objorderingDoctor.pecosField=String.valueOf(csRec.PECOS_PACID__c)!=null?true:false;
                            objorderingDoctor.phoneNumberField=String.valueOf(ct.Phone)!=null?String.valueOf(ct.Phone):null;
                            objorderingDoctor.faxNumberField=String.valueOf(ct.Fax)!=null?String.valueOf(ct.Fax):null;
                            objWrapper.orderingDoctor = objorderingDoctor;
                        }
                    }
                }  
                System.debug('mapAccounts--'+mapAccounts);
                if(!mapAccounts.isEmpty() && csRec.AccountId!=null){
                    Account actRec = new Account(); 
                    actRec = mapAccounts.get(csRec.AccountId);
                    objWrapper.firstField=actRec.FirstName!=null?actRec.FirstName:null;
                    objWrapper.middleField=actRec.MiddleName!=null?actRec.MiddleName:null;
                    objWrapper.lastField=actRec.LastName!=null?actRec.LastName:null;
                    objWrapper.birthDateField=String.valueOf(actRec.PersonBirthdate)!=null?String.valueOf(actRec.PersonBirthdate):null;
                    objWrapper.reimbursementPatientID=String.valueOf(actRec.WorkstationPatientID__c) != null ? String.valueOf(actRec.WorkstationPatientID__c) : '0';//Integer.valueOf(EnumRecords.get(csRec.Service_Type__c))!=null?Integer.valueOf(EnumRecords.get(csRec.Service_Type__c)):null;//Integer.valueOf(actRec.Id);//actRec.Id;!=null?Integer.valueOf(actRec.Id):null; 
                    objWrapper.SalesforceID=String.valueOf(actRec.Id)!=null?String.valueOf(actRec.Id):null;
                    objWrapper.SalesforceContactID=String.valueOf(actRec.PersonContactId)!=null?String.valueOf(actRec.PersonContactId):null;
                    objWrapper.brightreeIDField=String.valueOf(actRec.BrightreePTKey__c)!=null?String.valueOf(actRec.BrightreePTKey__c):null;
                    objWrapper.externalIDField=String.valueOf(actRec.Id)!=null?String.valueOf(actRec.Id):null;//'H35896';
                    objWrapper.genderField = String.valueOf(EnumRecords.get(actRec.Sex__c))!=null?String.valueOf(EnumRecords.get(actRec.Sex__c)):null;
                    //if(actRec.FRS_Plan__c!=null){ 
                         List<caseWrapperClass.Payor> PayorsList = new List<caseWrapperClass.Payor>();
                       // caseWrapperClass.Payor objpayorsField = new caseWrapperClass.Payor();
                        if(!mapAccountMemberPlan.isEmpty()){
                            System.debug('mapAccountMemberPlan--'+mapAccountMemberPlan);
                 for(MemberPlan memRec:mapAccountMemberPlan.get(csRec.AccountId)){
                     caseWrapperClass.Payor objpayorsField = new caseWrapperClass.Payor();
                        //objpayorsField.payorLevel='1';
                        objpayorsField.payorLevel=String.valueOf(memRec.PrimarySecondaryTertiary)!=null?String.valueOf(EnumRecords.get(memRec.PrimarySecondaryTertiary)):null;
                        objpayorsField.groupNumber=String.valueOf(memRec.GroupNumber)!=null?String.valueOf(memRec.GroupNumber):null;
                        objpayorsField.relationship=String.valueOf(EnumRecords.get(memRec.RelationshipToSubscriber))!=null?String.valueOf(EnumRecords.get(memRec.RelationshipToSubscriber)):null;
                        objpayorsField.startDate=String.valueOf(memRec.EffectiveFrom)!=null?String.valueOf(memRec.EffectiveFrom):null;
                        objpayorsField.SubscriberFirstName=String.valueOf(memRec.Subscriber_Name__c)!=null?String.valueOf(memRec.Subscriber_Name__c):null;
                        objpayorsField.SubscriberLastName=String.valueOf(memRec.Subscriber_Name__c)!=null?String.valueOf(memRec.Subscriber_Name__c):null;
                        System.debug('In_Network_Pay_Percentage--'+String.valueOf(memRec.Plan.In_Network_Pay_Percentage__c));
                        objpayorsField.payPercentField=String.valueOf(memRec.Plan.In_Network_Pay_Percentage__c)!=null?String.valueOf(memRec.Plan.In_Network_Pay_Percentage__c):'0';
                        if(csRec.Service_Type__c=='LifeVest'){
                      objpayorsField.brightreeIDField=String.valueOf(memRec.Plan.BT_LV_Payer_Id__c)!=null?String.valueOf(memRec.Plan.BT_LV_Payer_Id__c):null;
                          /*  if(BTPId!=null){
                       Map<ID,PurchaserPlan> mapPurchasePlans = new Map<Id,PurchaserPlan>([Select Id,BT_LV_Payer_Id__c,Brightree_Payer_Id_CDx__c From PurchaserPlan Where Id=:BTPId]);
                                System.debug('mapPurchasePlans--'+mapPurchasePlans);
                               if(!mapPurchasePlans.isEmpty()){
                                objpayorsField.brightreeIDField=mapPurchasePlans.get(BTPId).BT_LV_Payer_Id__c;
                               }
                            }else{
                            objpayorsField.brightreeIDField=null;
                            }
                        }*/
                        }
                     else{
                       objpayorsField.brightreeIDField=String.valueOf(memRec.Plan.Brightree_Payer_Id_CDx__c)!=null?String.valueOf(memRec.Plan.Brightree_Payer_Id_CDx__c):null;
                           /* if(BTPId1!=null){
                              Map<ID,PurchaserPlan> mapPurchasePlans = new Map<Id,PurchaserPlan>([Select Id,BT_LV_Payer_Id__c,Brightree_Payer_Id_CDx__c From PurchaserPlan Where Id=:BTPId1]);
                         System.debug('mapPurchasePlans11--'+mapPurchasePlans);
                               if(!mapPurchasePlans.isEmpty()){
                                objpayorsField.brightreeIDField=mapPurchasePlans.get(BTPId1).Brightree_Payer_Id_CDx__c;
                               }
                            //}else{
                             objpayorsField.brightreeIDField=null;
                            //}*/
                        }
                        //objpayorsField.deductibleField='0';
                        //objpayorsField.policyNumber=String.valueOf(memRec.HCNMemberId__c)!=null?String.valueOf(memRec.HCNMemberId__c):'';
                      //  objpayorsField.IncludeOnSO=false;
                        objpayorsField.AuthRequired=csRec.Integration_Authorization_Required__c;
                        CarePreauth cpRec = new CarePreauth();
                        if(!mapCareAuth.isEmpty()){
                        cpRec = mapCareAuth.get(csRec.Id);
                        if(cpRec!= null){
                            objpayorsField.PAREffectiveDate = cpRec.Start_Date_of_Authorization__c;
                            objpayorsField.PARExpirationDate = cpRec.End_Date_of_Authorization__c;
                            objpayorsField.PARNumber = cpRec.Authorization_Reference_Number__c;
                            objpayorsField.PARDescriptionField = cpRec.Authorization_Outcome_Decision__c;
                        }
                        }
                        PayorsList.add(objpayorsField);
                        }
                        }
                        if(PayorsList!=null){
                            objWrapper.payorsField=PayorsList;
                        }
                   // }                
                } 
              //  if(!mapOrders.isEmpty() && mapOrders.get(csRec.Id)!=null){
                  //  for(Order relOrRec:mapOrders.get(csRec.Id)){
                        caseWrapperClass.SalesOrder objsalesOrder = new caseWrapperClass.SalesOrder();
                        objsalesOrder.ScheduledDeliveryDateTimeField=null;//Integer.valueOf(relOrRec.Delivery_Date_On_or_Before__c)!=null?Integer.valueOf(relOrRec.Delivery_Date_On_or_Before__c):null;
                        // objsalesOrder.StopDateField=String.valueOf(relOrRec.EndDate)!=null?String.valueOf(relOrRec.EndDate):'';
                        // objsalesOrder.StopReasonField='1'; //Integer.valueOf(relOrRec.Reason_Code__c)!=null?Integer.valueOf(relOrRec.Reason_Code__c):null;
                       if(csRec.Service_Type__c!='LifeVest'){
                        objsalesOrder.SalesOrderClassificationFieldIDField='New Order'+' '+String.valueOf(csRec.Service_Type__c);//Integer.valueOf(relOrRec.Type);
                       }else if(csRec.Service_Type__c=='LifeVest'){
                           objsalesOrder.SalesOrderClassificationFieldIDField='New Order';
                       }
                       // if(!mapOrderItem.isEmpty() && mapOrderItem.get(relOrRec.Id)!=null){
                          //  for(OrderItem ort:mapOrderItem.get(relOrRec.Id)){
                                System.debug('service--'+csRec.Service_Type__c);
                 for(MemberPlan memRec:mapAccountMemberPlan.get(csRec.AccountId)){
                      if(memRec.PrimarySecondaryTertiary=='Primary'){
                                System.debug('coverage--'+memRec.Coverage_Sheet_Type__c);
                                if(csRec.Service_Type__c=='HFMS' && memRec.Coverage_Sheet_Type__c=='MediCare'){
                                    objsalesOrder.branchFieldIDField=String.valueOf(EnumRecords.get('PARSIPPANY'))!=null?String.valueOf(EnumRecords.get('PARSIPPANY')):null;
                                    objsalesOrder.branchFieldValueField='PARSIPPANY';
                                    objsalesOrder.facilityFieldIDField=EnumRecords.get('ZOLL Lab Services Parsippany')!=null?EnumRecords.get('ZOLL Lab Services Parsippany'):null;
                                    objsalesOrder.facilityFieldValueField='PARSIPPANY';
                                }
                                else if(csRec.Service_Type__c=='HST' && memRec.Coverage_Sheet_Type__c=='MediCare'){
                                    objsalesOrder.branchFieldIDField=String.valueOf(EnumRecords.get('SAN JOSE'))!=null?String.valueOf(EnumRecords.get('SAN JOSE')):null;
                                    objsalesOrder.branchFieldValueField='San Jose';
                                    objsalesOrder.facilityFieldIDField=EnumRecords.get('ZOLL Lab Services San Jose')!=null?EnumRecords.get('ZOLL Lab Services San Jose'):null;
                                    objsalesOrder.facilityFieldValueField='San Jose';
                                }else{
                                    objsalesOrder.branchFieldIDField=String.valueOf(EnumRecords.get('PITTSBURGH'))!=null?String.valueOf(EnumRecords.get('PITTSBURGH')):null;
                                    objsalesOrder.branchFieldValueField='Pittsburgh';
                                   // objsalesOrder.facilityFieldIDField=String.valueOf(EnumRecords.get('PITTSBURGH'))!=null?String.valueOf(EnumRecords.get('PITTSBURGH')):null;
                                    objsalesOrder.facilityFieldIDField=EnumRecords.get('ZOLL Lab Services Pittsburgh')!=null?EnumRecords.get('ZOLL Lab Services Pittsburgh'):null;
                                    objsalesOrder.facilityFieldValueField='Pittsburgh';
                                }
                 }
                 }
                            //}
                       // }
                 for(MemberPlan memRec1:mapAccountMemberPlan.get(csRec.AccountId)){
                      if(memRec1.PrimarySecondaryTertiary=='Primary'){
                        if(memRec1.Coverage_Sheet_Type__c=='MediCare'){
                            objsalesOrder.placeOfServiceFieldIDField=EnumRecords.get('Independent Laboratory')!=null?EnumRecords.get('Independent Laboratory'):null;
                        }
                        else{
                            objsalesOrder.placeOfServiceFieldIDField=EnumRecords.get('Home')!=null?EnumRecords.get('Home'):null;
                        }
                 }
                 }
                        objsalesOrder.WIPStateKeyField=EnumRecords.get(csRec.WIP_Status__c)!=null?EnumRecords.get(csRec.WIP_Status__c):null;
                        objsalesOrder.OrderingDoctorFieldAddressLine1Field= String.valueOf(csRec.Prescribing_Physician__r.MailingStreet)!=null?String.valueOf(csRec.Prescribing_Physician__r.MailingStreet):null;
                        objsalesOrder.OrderingDoctorFieldCityField= String.valueOf(csRec.Prescribing_Physician__r.MailingCity)!=null?String.valueOf(csRec.Prescribing_Physician__r.MailingCity):null;
                        objsalesOrder.OrderingDoctorFieldPostalCodeField= String.valueOf(csRec.Prescribing_Physician__r.MailingPostalCode)!=null?String.valueOf(csRec.Prescribing_Physician__r.MailingPostalCode):null;
                        objsalesOrder.OrderingDoctorFieldStateField= String.valueOf(csRec.Prescribing_Physician__r.MailingState)!=null?String.valueOf(csRec.Prescribing_Physician__r.MailingState):null;
                        objsalesOrder.OrderingDoctorFieldNPIField= String.valueOf(csRec.Prescribing_Physician__r.NPI__c)!=null?String.valueOf(csRec.Prescribing_Physician__r.NPI__c):null;
                        objsalesOrder.OrderingDoctorFirstField= String.valueOf(csRec.Prescribing_Physician__r.FirstName)!=null?String.valueOf(csRec.Prescribing_Physician__r.FirstName):null;
                        objsalesOrder.OrderingDoctorLastField= String.valueOf(csRec.Prescribing_Physician__r.LastName)!=null?String.valueOf(csRec.Prescribing_Physician__r.LastName):null;
                        objsalesOrder.RenderingProviderFieldFacilityFieldIDField=objsalesOrder.facilityFieldIDField;
                        objsalesOrder.RenderingProviderFieldFacilityFieldValueField=objsalesOrder.facilityFieldValueField;
                        objsalesOrder.SalesforceID=String.valueOf(csRec.Id);
                        objsalesOrder.CoverageVerifiedField= true;
                        objsalesOrder.InsuranceVerifiedField= true;
                        objsalesOrder.eClaimsAttachmentField= false;
                  if(!mapCareAuth.isEmpty()){
                      CarePreauth caRec = new CarePreauth();
                        caRec = mapCareAuth.get(csRec.Id);
                        if(caRec!= null){
                        objsalesOrder.CustomFieldAuthOutcome= String.valueOf(EnumRecords.get(caRec.Authorization_Outcome_Decision__c))!=null?String.valueOf(EnumRecords.get(caRec.Authorization_Outcome_Decision__c)):null;
                        }
                  }
                       // objsalesOrder.CustomFieldZeroRevenue=csRec.Department__c;
                        //objsalesOrder.CustomFieldDowncodeReason= csRec.Downcode_Reason__c!=null?'1':'0';
                        objsalesOrder.SalesOrderAutoConfirmInfoFieldAutoConfirmField=csRec.WIP_State__c=='41 Confirmation Pending'?true:false;
                        objsalesOrder.externalIDField=csRec.Id;
                        if(mapCareAuth.get(csRec.Id)!=null){
                            CarePreauth cpRec= new CarePreauth();
                            cpRec=mapCareAuth.get(csRec.Id);
                            objsalesOrder.CustomFieldAuthOutcome=String.valueOf(EnumRecords.get(cpRec.Reason_for_Denial_Withdrawal__c))!=null?String.valueOf(EnumRecords.get(cpRec.Reason_for_Denial_Withdrawal__c)):null;
                        }
                        objWrapper.salesOrder = objsalesOrder;
                        //if(!mapOrderItem.isEmpty() && mapOrderItem.get(relOrRec.Id)!=null){
                          //  for(OrderItem oiRec:mapOrderItem.get(relOrRec.Id)){
                           //     if(oiRec!=null){
                                    List<caseWrapperClass.SalesOrderItem> salesOrderItemsList = new List<caseWrapperClass.SalesOrderItem>();
                                    caseWrapperClass.SalesOrderItem objSalesOrderItemsField= new caseWrapperClass.SalesOrderItem();
                                   // objSalesOrderItemsField.ItemIdField=String.valueOf(oiRec.Product2.Name)!=null?String.valueOf(oiRec.Product2.Name):null;
                                   // objSalesOrderItemsField.PriceOptionFieldID='1';
                                   // objSalesOrderItemsField.PriceTypeField='2';
                                    //objSalesOrderItemsField.ProcCodeField=String.valueOf(oiRec.Product2.ProductCode)!=null?String.valueOf(oiRec.Product2.ProductCode):null;
                                    //objSalesOrderItemsField.QtyField=String.valueOf((Integer)oiRec.Quantity)!=null?String.valueOf((Integer)oiRec.Quantity):null;
                                    objSalesOrderItemsField.IsOffTheShelf=csRec.Off_the_Shelf__c;
                                    objSalesOrderItemsField.lengthOfNeed=String.valueOf(csRec.Estimated_Length_Of_Need__c)!=null?String.valueOf(csRec.Estimated_Length_Of_Need__c):null;
                                    objSalesOrderItemsField.lengthOfNeedUnits=String.valueOf(csRec.Estimated_Length_Of_Need_Units__c)!=null?String.valueOf(csRec.Estimated_Length_Of_Need_Units__c):null;
                                    objSalesOrderItemsField.ServiceType=String.valueOf(csRec.Service_Type__c)!=null?String.valueOf(csRec.Service_Type__c):null;
                 for(MemberPlan memRec2:mapAccountMemberPlan.get(csRec.AccountId)){
                      if(memRec2.PrimarySecondaryTertiary=='Primary'){
                                    System.debug('objSalesOrderItemsFieldAfter--'+objSalesOrderItemsField);
                                    if(csRec.Service_Type__c=='HFMS' && memRec2.Coverage_Sheet_Type__c=='MediCare'){
                                        objWrapper.branchFieldIDField=String.valueOf(EnumRecords.get('PARSIPPANY'))!=null?String.valueOf(EnumRecords.get('PARSIPPANY')):null;
                                        objWrapper.branchFieldValueField='PARSIPPANY';
                                        objWrapper.facilityFieldIDField=EnumRecords.get('ZOLL Lab Services Parsippany')!=null?EnumRecords.get('ZOLL Lab Services Parsippany'):null;
                                        objWrapper.facilityFieldValueField='PARSIPPANY';
                                    }
                                    else if(csRec.Service_Type__c=='HST' && memRec2.Coverage_Sheet_Type__c=='MediCare'){
                                        objWrapper.branchFieldIDField=String.valueOf(EnumRecords.get('SAN JOSE'))!=null?String.valueOf(EnumRecords.get('SAN JOSE')):null;
                                        objWrapper.branchFieldValueField='San Jose';
                                        objWrapper.facilityFieldIDField=EnumRecords.get('ZOLL Lab Services San Jose')!=null?EnumRecords.get('ZOLL Lab Services San Jose'):null;
                                        objWrapper.facilityFieldValueField='San Jose';
                                    }else{
                                        objWrapper.branchFieldIDField=String.valueOf(EnumRecords.get('PITTSBURGH'))!=null?String.valueOf(EnumRecords.get('PITTSBURGH')):null;
                                        objWrapper.branchFieldValueField='Pittsburgh';
                                       // objWrapper.facilityFieldIDField=String.valueOf(EnumRecords.get('PITTSBURGH'))!=null?String.valueOf(EnumRecords.get('PITTSBURGH')):null;
                                        objWrapper.facilityFieldIDField=EnumRecords.get('ZOLL Lab Services Pittsburgh')!=null?EnumRecords.get('ZOLL Lab Services Pittsburgh'):null;
                                        objWrapper.facilityFieldValueField='Pittsburgh';
                                    }
                 }
                 }
                                    salesOrderItemsList.add(objSalesOrderItemsField);
                                    if(objSalesOrderItemsField!=null){
                                        objWrapper.salesOrder.SalesOrderItemsField = salesOrderItemsList;
                                        //objWrapper.SalesOrderItemsField.add(objSalesOrderItemsField);
                                    }
                                    else{
                                        System.debug('objSalesOrderItemsFieldExcep--'+objSalesOrderItemsField);
                                        
                                    }
                if(!mapCareDiagnosis.isEmpty() && mapCareDiagnosis.get(csRec.Id)!=null){
                    System.debug('mapCareDiagnosis--'+mapCareDiagnosis);
                    List<caseWrapperClass.DiagnosisCode> DiagnosisCodesList = new List<caseWrapperClass.DiagnosisCode>();
                    Integer i=0;
                    for(HealthCondition relDiaRec:mapCareDiagnosis.get(csRec.Id)){ 
                       i++;
                        caseWrapperClass.DiagnosisCode objSalesdiagnosisCodes= new caseWrapperClass.DiagnosisCode();
                        objSalesdiagnosisCodes.icdCode=String.valueOf(relDiaRec.Code_Set_Code__c)!=null?String.valueOf(relDiaRec.Code_Set_Code__c):null;
                        if(relDiaRec.Code_Set_Code__c!=null){
                             System.debug('relDiaRec.Code_Set_Code__c--'+relDiaRec.Code_Set_Code__c);
                        objSalesdiagnosisCodes.description=String.valueOf(relDiaRec.Code_Set__r.CodeDescription)!=null?String.valueOf(relDiaRec.Code_Set__r.CodeDescription):null;
                        }
                        objSalesdiagnosisCodes.diagType='2';
                        objSalesdiagnosisCodes.selectedForUse=true;
                        objSalesdiagnosisCodes.sequence=String.valueOf(i);
                        DiagnosisCodesList.add(objSalesdiagnosisCodes);
                    }
                        if(DiagnosisCodesList!=null){
                             System.debug('DiagnosisCodesList--'+DiagnosisCodesList);
                            //objWrapper.salesOrder.DiagnosisCodesField = DiagnosisCodesList;
                            objWrapper.diagnosisCodesField=DiagnosisCodesList;
                    }
                }
                ListWrapper.add(objWrapper);
                mapWrapper.put(csRec.Id,ListWrapper);
                System.debug('mapWrapper--'+mapWrapper);
                SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
                customEvent.External_Ids__c = JSON.serialize(buildExternalIdsMap(mapAccounts.get(csRec.AccountId)));
                customEvent.Object_Type__c = 'Case';
                customEvent.Event_Type__c = 'Send to Billing'; 
                customEvent.RecordId__c = csRec.Id;
                customEvent.LastModifiedByID__c = (String)csRec.get('LastModifiedbyId');
                String jsonFile=JSON.serialize(ListWrapper);
                jsonFile = jsonFile.substring(1, jsonFile.length() - 1);
                if(mapStrVsObject!=null){
                    String jsonFile2 = JSON.serialize(mapStrVsObject);
                    Map<String, Object> jsonObj1 = (Map<String, Object>) JSON.deserializeUntyped(jsonFile);
                    Map<String, Object> jsonObj2 = (Map<String, Object>) JSON.deserializeUntyped(jsonFile2);
                    for (String key : jsonObj2.keySet()) {
                        jsonObj1.put(key, jsonObj2.get(key));
                    }
                    String mergedJson = JSON.serialize(jsonObj1);
                    System.debug('mergedJson----'+mergedJson);
                    customEvent.ChangedFields__c =mergedJson;
                }
                if(mapStrVsObject==null){
                    customEvent.ChangedFields__c =jsonFile;
                }
                System.debug('JSON---'+customEvent.ChangedFields__c);
                eventsToPublish.add(customEvent);
                createSendToBillingTask(csRec, oldRecordMap.get(csRec.Id));
            }
            for (Schema.SObjectField field : Schema.getGlobalDescribe().get('Case').getDescribe().fields.getMap().values()) {
                String fieldName1 = String.valueOf(field);
                if(fieldName1 == 'RecordTypeId'){
                    //RecordTypeIdExists = true;
                    Break;
                }
            }
            system.debug('==eventsToPublish=='+eventsToPublish);

            // Publish the custom events
            if (!eventsToPublish.isEmpty()) {
                Map<String, Schema.SObjectField> fieldMap = Task.sObjectType.getDescribe().fields.getMap();
          
                // Get all of the fields on the object
                Set<String> setFieldNames = fieldMap.keySet();
                list<String> lstFieldNames = new List<String>(setFieldNames);

                List<Task> relatedTasks = Database.query(
                    'SELECT ' + String.join(lstFieldNames, ', ') +
                    ' FROM Task ' +
                    'WHERE WhatId IN :caseIds'
                );

                System.debug('relatedTasks: ' + relatedTasks);
                Map<Id, List<Task>> tasksToCaseId = new Map<Id, List<Task>>();
                for (Task task : relatedTasks) {
                    if (tasksToCaseId.get(task.WhatId) == null) {
                        tasksToCaseId.put(task.WhatId, new List<Task>());
                    }
                    tasksToCaseId.get(task.WhatId).add(task);
                }
                for (SalesforceUpdates__e event : eventsToPublish) {
                    event.BT_Notes__c = JSON.serialize(tasksToCaseId.get(event.RecordId__c));
                }
                EventBus.publish(eventsToPublish);
                ErrorLogger.logError('Events' ,'Trigger', 'platformEventsTriggerHelper' , 'captureAndPublishChangesforBrightTree','', JSON.serialize(eventsToPublish), null, null);
            }
        }catch(exception e){
            
            ErrorLogger.logError('Exception','Trigger', 'platformEventsTriggerHelper' , 'captureAndPublishChangesforBrightTree', '',null, e, null);
        }
        
    }   

    private static void createSendToBillingTask(Case parentCase, Case parentCaseOld) {
        System.debug('createSendToBillingTask');
        Map<String, Object> params = new Map<String, Object>();
        params.put('Case', parentCase);
        params.put('Case_Old', parentCaseOld);
        
        Flow.Interview.Send_Details_To_BT_AutoLaunched sendDetailsToBT = new Flow.Interview.Send_Details_To_BT_AutoLaunched(params);
        sendDetailsToBT.start();
        System.debug(sendDetailsToBT.getVariableValue('created_task'));
    }
    
    public class OrderWrapper{
        Map<Id, Map<String, Object>>  orderFieldsMap;
        
    }    

    private static Map<String, String> buildExternalIdsMap(Account relatedAccount) {
        Map<String, String> result = new Map<String, String>();
        result.put('HNumber__c', relatedAccount.HNumber__c);
        result.put('MNumber__c', relatedAccount.MNumber__c);
        result.put('SNumber__c', relatedAccount.SNumber__c);
        result.put('ZNumber__c', relatedAccount.ZNumber__c);
        return result;
    }
}
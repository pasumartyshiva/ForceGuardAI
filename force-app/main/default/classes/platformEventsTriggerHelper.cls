public class platformEventsTriggerHelper {
    
    public static void captureAndPublishChanges(String objectName, List<sObject> newRecords, Map<Id, sObject> oldRecordMap) {
        List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
        sObject oldRecord;
        Map<String, Object> changedFields = new Map<String, Object>();
        Map<String, Object> externalFields = new Map<String, Object>();  
        Map<Id,Id> oldAccountIdMap = new Map<Id,Id>();
        Map<sObject,sObject> MapAccountOldNew = new Map<sObject,sObject> ();
        Map<Id, Map<String, object>> changedFieldsMap = new Map<Id, Map<String, object>>() ;
        Map<Id, Map<String, object>> externalFieldsMap = new Map<Id, Map<String, object>>() ;
        for (sObject updatedAccount : newRecords) {
            oldAccountIdMap.put(updatedAccount.Id,oldRecordMap.get(updatedAccount.Id).Id);
            MapAccountOldNew.put(updatedAccount,oldRecordMap.get(updatedAccount.id));
        }
        System.debug('oldAccountIdMap=' + oldAccountIdMap);
        System.debug('MapAccountOldNew=' + MapAccountOldNew);
        changedFieldsMap = getChangedFields(objectName, MapAccountOldNew);
        externalFieldsMap = getExternalFields(objectName,newRecords);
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
        }
    }
    
    public static id getIntegegrationUserId(){
        
        id uId = [Select id from user where email='evanhorn@zoll.com'].id;
        return uId;
    }
    
    
    public static void captureAndPublishChangesonInsert(string objectName, List<sObject> newRecords) {
        
        List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
        Map<Id, Map<String, object>> changedFieldsMap = new Map<Id, Map<String, object>>() ;
        Map<Id, Map<String, object>> externalFieldsMap = new Map<Id, Map<String, object>>() ;
        Map<Id,sObject> MapAccountNew = new Map<Id,sObject> ();
        for (sObject updatedRecord : newRecords) {
            
            MapAccountNew.put(updatedRecord.Id,updatedRecord);
        }
        
        
        Map<String, Object> changedFields = new Map<String, Object>();
        Map<String, Object> externalFields = new Map<String, Object>(); 
        
        changedFieldsMap = getFields(objectName,newRecords);
        externalFieldsMap = getExternalFields(objectName,newRecords);
        for (sObject updatedRecord : newRecords) {
            
            changedFields = changedFieldsMap.get(updatedRecord.id);
            externalFields = externalFieldsMap.get(updatedRecord.id);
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
        }
    }
    
    
    private static Map<Id, Map<String, object>> getChangedFields( String objectName, Map<sObject,sObject> MapObjectOldNew) {
        Map<String, object> changedFields = new Map<String, object>();
        Map<Id, Map<String, object>> changedFieldsMap = new Map<Id, Map<String, object>>() ;
        System.debug('MapObjectOldNew=' + MapObjectOldNew);
        for(sObject Acc: MapObjectOldNew.keyset()){
            changedFields = new Map<String, object>();
            sObject oldRecord = MapObjectOldNew.get(Acc);
            
            // Iterate through all fields on the object
            for (Schema.SObjectField field : Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().values()) {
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
    }
    
    private static Map<Id, Map<String, Object>> getExternalFields( String objectName, List<sObject> newRecords) {
        
        Map<String, Object> externalFields = new Map<String, Object>();
        Map<Id, Map<String, Object>> externalFieldsMap = new Map<Id, Map<String, Object>>() ;
        for(sObject Acc: newRecords){
            externalFieldsMap = new Map<Id, Map<String, Object>>() ;
            // Iterate through all fields on the Account object
            for (Schema.SObjectField field : Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().values()) {
                String fieldName = String.valueOf(field);
                Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
                // Check if the field type is external id
                
                if(fieldDescribe.isExternalId() && Acc.get(fieldName) !=null){
                    externalFields.put(fieldName, Acc.get(fieldName));
                }
                
            }
            externalFieldsMap.put(Acc.Id,externalFields);
        }System.debug('externalFieldsMap=' + externalFieldsMap);
        return externalFieldsMap;
        
    }
    
    private static Map<Id, Map<String, Object>> getFields(string objectName, List<sObject> newRecords) {
        Map<String, Object> changedFields = new Map<String, Object>();
        Map<Id, Map<String, Object>> changedFieldsMap = new Map<Id, Map<String, Object>>() ;
        
        for(sObject Acc: newRecords){
            changedFields = new Map<String, Object>();
            // Iterate through all fields on the Contact object
            for (Schema.SObjectField field : Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().values()) {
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
    }
    
    private static String getRecordTypeId(string objectName, sObject updatedAccount){
        
        
        String recordtypeId;
        // Get the SObjectType
        Schema.SObjectType objectType = Schema.getGlobalDescribe().get(objectName);
        String queryString = 'SELECT recordtypeid '+ objectName+' limit 1';
        List<sObject> RecordtypeIDObject = Database.query(queryString);
        recordtypeId = JSON.serialize(RecordtypeIDObject[0]);
        // Get the RecordTypeInfo
        Schema.DescribeSObjectResult objectDescribe = objectType.getDescribe();
        
        return recordtypeId;
        
    }
    
    
    public static void captureAndPublishChangesforSales(List<Order> newRecords, Map<Id, Order> oldRecordMap) {
        
        Map<Id, Order> updatedOrdersMap = new Map<Id, Order>(newRecords);
        set<Id> setOrderIds = new set<Id>();
        List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
        Map<Id, List<OrderItem>> orderToOrderItemsMap = new Map<Id, List<OrderItem>>();
        Map<Id,Map<id,Map<String, Object>>>  orderFieldsMapMain = new Map<Id,Map<id,Map<String, Object>>> () ;
        Map<Id, Map<String, Object>>  orderFieldsMap = new Map<Id, Map<String, Object>> () ;
        Map<Id, Map<String, Object>> orderItemFieldsMap = new Map<Id, Map<String, Object>>() ;
        
        Map<String, Object> orderChangedFields = new Map<String, Object>();
        Map<String, Object> orderItemchangedFields = new Map<String, Object>();
        List<String> fields = new List<String>();
        String fieldName;
        setOrderIds.addAll(updatedOrdersMap.keySet());
        map<Order, Boolean> mapUserOrder = new map<Order, Boolean>();
        id integrationUserId = getIntegegrationUserId();
        
        for(order obj: newRecords){
            if(obj.lastmodifiedbyId == integrationUserId){
                mapUserOrder.put(obj,true);
            }else{
                mapUserOrder.put(obj,false);
            }
        }
        
        // Retrieve OrderItem records related to updated Orders
        for (Schema.SObjectField field : Schema.getGlobalDescribe().get('OrderItem').getDescribe().fields.getMap().values()) {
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
        String queryString = 'SELECT '+fResult+' FROM OrderItem WHERE OrderId IN :setOrderIds';
        List<OrderItem> orderItemRecords = Database.query(queryString);
        // Organize OrderItem records by Order ID
        for (OrderItem orderItem : orderItemRecords) {
            if (!orderToOrderItemsMap.containsKey(orderItem.OrderId)) {
                orderToOrderItemsMap.put(orderItem.OrderId, new List<OrderItem>());
            }
            orderToOrderItemsMap.get(orderItem.OrderId).add(orderItem);
        }
        System.debug('mapUserOrder=' + mapUserOrder);
        List <OrderWrapper> OWlist = new list <OrderWrapper>();
        // Your logic to process Order and OrderItem records
        for (Order updatedOrder : updatedOrdersMap.values()) {
            Order oldRecord = oldRecordMap.get(updatedOrder.Id);
            if(mapUserOrder!=null || mapUserOrder.get(updatedOrder) == false){
                if(oldRecord.status!=updatedOrder.status && updatedOrder.status == 'Activated'){
                    // Process updated Order record
                    OrderWrapper ow = new OrderWrapper();
                    orderChangedFields = new Map<String, Object>();
                    for (Schema.SObjectField field : Schema.getGlobalDescribe().get('Order').getDescribe().fields.getMap().values()) {
                        fieldName = String.valueOf(field);
                        if (updatedOrder.get(fieldName) !=null) {
                            orderChangedFields.put(fieldName, updatedOrder.get(fieldName));
                        }
                        
                    }
                    orderItemFieldsMap = new Map<Id, Map<String, Object>>() ;
                    
                    // Retrieve related OrderItem records using the map
                    List<OrderItem> relatedOrderItems = orderToOrderItemsMap.get(updatedOrder.Id);
                    if (relatedOrderItems != null) {
                        //ParenttoOrderItemsMap.put(updatedOrder,relatedOrderItems);
                        for (OrderItem orderItem : relatedOrderItems) {
                            
                            orderItemchangedFields = new Map<String, Object>();
                            for (Schema.SObjectField field : Schema.getGlobalDescribe().get('OrderItem').getDescribe().fields.getMap().values()) {
                                fieldName = String.valueOf(field);
                                if (orderItem.get(fieldName) !=null) {
                                    orderItemchangedFields.put(fieldName, orderItem.get(fieldName));
                                    
                                }
                                
                            }
                            
                            
                            orderItemFieldsMap.put(orderItem.id,orderItemchangedFields);
                            
                            
                        }
                    }
                    orderChangedFields.put('OrderItems',orderItemFieldsMap.values());
                    orderFieldsMap.put(updatedOrder.Id,orderChangedFields);
                    
                    ow.orderFieldsMap = orderFieldsMap;
                    SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
                    customEvent.Object_Type__c = 'Order';
                    customEvent.Event_Type__c = 'Sales Order Update event';
                    customEvent.RecordId__c = updatedOrder.id;
                    customEvent.LastModifiedByID__c = updatedOrder.LastModifiedByID;
                    customEvent.ChangedFields__c = JSON.serialize(orderFieldsMap.get(updatedOrder.id));
                    
                    eventsToPublish.add(customEvent);
                    system.debug('==customEvent=='+customEvent);
                    system.debug('==eventsToPublish=='+eventsToPublish);
                    system.debug('==updatedOrder.id=='+updatedOrder.id);
                    
                    OWlist.add(ow);
                }
            }
        }
        
        system.debug('==eventsToPublish=='+eventsToPublish.size());
        system.debug('==OWlist=='+OWlist);
        
        // Publish the custom events
        if (!eventsToPublish.isEmpty()) {
            EventBus.publish(eventsToPublish);
            
        }
        
    }
    
    public static void captureEOUChanges(String objectName, List<sObject> newRecords, Map<Id, sObject> oldRecordMap) {
        List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
        sObject oldRecord;
        Map<String, Object> changedFields = new Map<String, Object>();
        Map<String, Object> externalFields = new Map<String, Object>();  
        Map<Id,Id> oldAccountIdMap = new Map<Id,Id>();
        Map<sObject,sObject> MapAccountOldNew = new Map<sObject,sObject> ();
        Map<Id, Map<String, object>> changedFieldsMap = new Map<Id, Map<String, object>>() ;
        Map<Id, Map<String, object>> externalFieldsMap = new Map<Id, Map<String, object>>() ;
        for (sObject updatedAccount : newRecords) {
            oldAccountIdMap.put(updatedAccount.Id,oldRecordMap.get(updatedAccount.Id).Id);
            MapAccountOldNew.put(updatedAccount,oldRecordMap.get(updatedAccount.id));
        }
        System.debug('oldAccountIdMap=' + oldAccountIdMap);
        System.debug('MapAccountOldNew=' + MapAccountOldNew);
        changedFieldsMap = getChangedFields(objectName, MapAccountOldNew);
        externalFieldsMap = getExternalFields(objectName,newRecords);
        for (sObject updatedRecord : newRecords) {
            map<String,Object> mapEOUUpdates = new map<String,Object>();
            mapEOUUpdates.put('WorkstationPatientID',updatedRecord.get('WorkstationPatientID__c'));
            mapEOUUpdates.put('WorkstationOrderID',updatedRecord.get('WorkstationOrderID__c'));
            mapEOUUpdates.put('BrightreePTKey',updatedRecord.get('BrightreePTKey__c'));
            mapEOUUpdates.put('EOU Date',updatedRecord.get('End_of_Use_Date__c'));
            mapEOUUpdates.put('EOU Reason',updatedRecord.get('Specific_End_Of_Use_Reason__c'));
            mapEOUUpdates.put('Days Remaining',updatedRecord.get('Days_Remaining__c') );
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
                customEvent.EOUUpdates__c = JSON.serialize(mapEOUUpdates);
                customEvent.LastModifiedByID__c = (String)updatedRecord.get('LastModifiedbyId');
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
        }
        
    }
    
    
    
    public class OrderWrapper{
        Map<Id, Map<String, Object>>  orderFieldsMap;
        
    }    
    
    
    
    
    
}
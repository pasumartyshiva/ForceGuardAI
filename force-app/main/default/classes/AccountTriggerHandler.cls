public without sharing class AccountTriggerHandler {
    public static Set<Id> setExecutedRecord = new Set<Id>();
    public static void onBeforeDelete(List<Account> records) {
        CT_GroupingSharingService.deleteGroupMembers(records);
    }
    
    /*public static void countAccountUpdateNew(List<Account> newList,Map<Id,Account> oldMap){
        Set<Id> parentAccountIds = new Set<Id>();
        for (Account childAccount : newList) {
            if (childAccount.ParentId != oldMap.get(childAccount.Id).ParentId) {
                if (childAccount.ParentId != null && !setExecutedRecord.contains(childAccount.ParentId)) {
                    parentAccountIds.add(childAccount.ParentId);
                }
                if (oldMap.get(childAccount.Id).ParentId != null && !setExecutedRecord.contains(oldMap.get(childAccount.Id).ParentId)) {
                    parentAccountIds.add(oldMap.get(childAccount.Id).ParentId);
                }
            }
        }
        calcChildAccountTotals(parentAccountIds);
    }*/

    public static void countAccount(List<Account> newList){
        Set<Id> accountIds = new Set<Id>();
        for(Account acc : newList) {
            if(acc.ParentId != null){
                accountIds.add(acc.ParentId);
            }
        }
        calcChildAccountTotals(accountIds);
    }

    public static void countAccountUpdate(List<Account> newList,Map<Id,Account> oldMap){
        Set<Id> accountIds = new Set<Id>();
        for(Account acc : newList){
            if(!setExecutedRecord.contains(acc.Id)){
                if(acc.ParentId != null){
                    accountIds.add(acc.ParentId);
                }
                if(acc.ParentId != oldMap.get(acc.Id).ParentId){
                    accountIds.add(oldMap.get(acc.Id).ParentId);
                }
            }
        }
        calcChildAccountTotals(accountIds);
    }

    private static void calcChildAccountTotals(Set<Id> parentAccountIds) {
        if (!parentAccountIds.isEmpty()){
            List<Account> parentAccountsToUpdate = new List<Account>();
            List<Account> parentAccounts = [
                SELECT Id, Name, Total_Child_Accounts__c, (SELECT Id FROM ChildAccounts)
                FROM Account
                WHERE Id IN :parentAccountIds
            ];
            for (Account acc : parentAccounts){
                if(acc.ChildAccounts.size()>0) acc.Total_Child_Accounts__c = acc.ChildAccounts.size();
                parentAccountsToUpdate.add(acc);
                setExecutedRecord.add(acc.Id);
            }
            if (!parentAccountsToUpdate.isEmpty()) update parentAccountsToUpdate;
        }
    }
    
    public static void POCPE(List<Account> newRecords){
        Map<Id, Map<String, Object>> getIdfields = new Map<Id, Map<String, Object>>();
        Map<id,user> mapOwnerIds = new Map<id,user>();
        Map<id,user> mapLastmodifiedIds = new Map<id,user>();
        Map<id,user> mapCreatedByIds = new Map<id,user>();
        Map<id,CT_Territory_Hierarchy__c > mapCTTerritories = new Map<id,CT_Territory_Hierarchy__c>();
        Map<id,PurchaserPlan> mapFRSplan = new Map<id,PurchaserPlan>();
        Map<id,OperatingHours> mapOH = new Map<id,OperatingHours>();
        Map<id,Individual> mapPI = new Map<id,Individual>();
        Map<id,Contact> mapPContact = new Map<id,Contact>();
        Map<id,Case> mapCP = new Map<id,Case>();
        Map<id,Account > mapPF = new Map<id,Account >();
        Map<id,List<Case>> mapRelatedCases = new Map<id,List<Case>>();
        Map<id,List<Contact>> mapRelatedContacts = new Map<id,List<Contact>>();
        Map<id,List<Order>> mapRelatedSalesOrders = new Map<id,List<Order>>();
        Map<id,List<Asset>> mapRelatedAssets = new Map<id,List<Asset>>();
        Map<id,List<ContactPointAddress>> mapRelatedAddresses = new Map<id,List<ContactPointAddress>>();
        Set<id> AccIds = new Set<Id>();
        Set<id> OwnerIds = new Set<Id>();
        Set<id> LMIds = new Set<Id>();
        Set<id> CRIds = new Set<Id>();
        Set<id> CTIds = new Set<Id>();
        Set<id> PlanIds = new Set<Id>();
        Set<id> OHIds = new Set<Id>();
        Set<id> PidIds = new Set<Id>();
        Set<id> PCIds = new Set<Id>();
        Set<id> CPIds = new Set<Id>();
        Set<id> PFIds = new Set<Id>();
        Map<Id, Map<String, Object>> consolidatedMap = new Map<Id, Map<String, Object>>();
        Map<Id, Map<Id, Map<String, Object>>> AccountconsolidatedMap = new Map<Id, Map<Id, Map<String, Object>>>();
        List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
        Map<String, Object> changedFields = new Map<String, Object>();
        List<String> fields = new List<String>();
        List<String> fieldslist = new List<String>();
        String fieldName;
        //getIdfields = platformEventsTriggerHelper.getRelatedLookupFields('Account', newRecords);
        set<String> strFields = new set<String>();
        for(id objId: getIdfields.keyset()){
            for(String str: getIdfields.get(objId).keyset()){
                strFields.add(str);
            }
            break;
        }
        for(Account obj: newRecords){
            AccIds.add(obj.id);  
            OwnerIds.add(obj.OwnerId);
            LMIds.add(obj.LastModifiedById); 
            CRIds.add(obj.CreatedById);
            CTIds.add(obj.CT_Territory__c);
            PlanIds.add(obj.FRS_Plan__c); 
            OHIds.add(obj.OperatingHoursId);
            PidIds.add(obj.PersonIndividualId);
            PCIds.add(obj.HealthCloudGA__PrimaryContact__c);
            CPIds.add(obj.HealthCloudGA__CarePlan__c);
            PFIds.add(obj.Primary_Facility__c);
        }
        
        mapOwnerIds = new Map<id,user>([Select id from user where id in: OwnerIds]);
        mapLastmodifiedIds = new Map<id,user>([Select id from user where id in: LMIds]);
        mapCreatedByIds = new Map<id,user>([Select id from user where id in: CRIds]);
        mapCTTerritories = new Map<id,CT_Territory_Hierarchy__c>([Select id from CT_Territory_Hierarchy__c where id in: CTIds]);
        mapFRSplan = new Map<id,PurchaserPlan>([Select id from PurchaserPlan where id in: PlanIds]);
        mapOH = new Map<id,OperatingHours>([Select id from OperatingHours where id in: OHIds]);
        mapPI = new Map<id,Individual>([Select id from Individual where id in: PidIds]);
        mapPContact = new Map<id,Contact>([Select id from Contact where id in: PCIds]);
        mapCP = new Map<id,Case>([Select id from Case where id in: CPIds]);
        mapPF = new Map<id,Account>([Select id from Account where id in: PFIds]);
        
        //Case
        for (Schema.SObjectField field : Schema.getGlobalDescribe().get('Case').getDescribe().fields.getMap().values()) {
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
        String queryString = 'SELECT '+fResult+' FROM Case WHERE AccountId IN :AccIds';
        List<Case> caseRecords = Database.query(queryString);
        
        //Sales Order
        for (Schema.SObjectField field : Schema.getGlobalDescribe().get('Order').getDescribe().fields.getMap().values()) {
            fieldName = String.valueOf(field);
            fieldslist.add(fieldName);
        }
        
        
        system.debug('==fields=='+fields);
        fResult = '';
        if (!fieldslist.isEmpty()) {
            fResult = fieldslist[0];
            
            for (Integer i = 1; i < fieldslist.size(); i++) {
                fResult += ', ' + fieldslist[i];
            }
        }
        
        System.debug('fResult=' + fResult);
        queryString = 'SELECT '+fResult+' FROM Order WHERE Patient_Inventory_Is_For__c IN :AccIds';
        List<Order> salesOrderRecords = Database.query(queryString);
        
        
         //Asset
         fieldslist = new List<String>();
        for (Schema.SObjectField field : Schema.getGlobalDescribe().get('Asset').getDescribe().fields.getMap().values()) {
            fieldName = String.valueOf(field);
            fieldslist.add(fieldName);
        }
        
        
        system.debug('==fields=='+fields);
        fResult = '';
        if (!fieldslist.isEmpty()) {
            fResult = fieldslist[0];
            
            for (Integer i = 1; i < fieldslist.size(); i++) {
                fResult += ', ' + fieldslist[i];
            }
        }
        
        System.debug('fResult=' + fResult);
        queryString = 'SELECT '+fResult+' FROM Asset WHERE AccountId IN :AccIds';
        List<Asset> assetRecords = Database.query(queryString);

        for(Account objAcc: newRecords){
            
            
            for (Id ownerId : mapOwnerIds.keySet()) {
                if (!consolidatedMap.containsKey(ownerId)) {
                    consolidatedMap.put(ownerId, new Map<String, Object>());
                }
                consolidatedMap.get(ownerId).put('Owner', mapOwnerIds.get(ownerId));
            }
            
            
            for (Id lastModifiedId : mapLastmodifiedIds.keySet()) {
                if (!consolidatedMap.containsKey(lastModifiedId)) {
                    consolidatedMap.put(lastModifiedId, new Map<String, Object>());
                }
                consolidatedMap.get(lastModifiedId).put('LastModified', mapLastmodifiedIds.get(lastModifiedId));
            }
            
            
            for (Id ctId : mapCTTerritories.keySet()) {
                if (!consolidatedMap.containsKey(ctId)) {
                    consolidatedMap.put(ctId, new Map<String, Object>());
                }
                consolidatedMap.get(ctId).put('CTTerritory', mapCTTerritories.get(ctId));
            }
            
            
            for (Id planId : mapFRSplan.keySet()) {
                if (!consolidatedMap.containsKey(planId)) {
                    consolidatedMap.put(planId, new Map<String, Object>());
                }
                consolidatedMap.get(planId).put('FRSPlan', mapFRSplan.get(planId));
            }
            
            
            for (Id ohId : mapOH.keySet()) {
                if (!consolidatedMap.containsKey(ohId)) {
                    consolidatedMap.put(ohId, new Map<String, Object>());
                }
                consolidatedMap.get(ohId).put('OperatingHours', mapOH.get(ohId));
            }
            
            
            for (Id piId : mapPI.keySet()) {
                if (!consolidatedMap.containsKey(piId)) {
                    consolidatedMap.put(piId, new Map<String, Object>());
                }
                consolidatedMap.get(piId).put('Individual', mapPI.get(piId));
            }
            
            
            for (Id pcId : mapPContact.keySet()) {
                if (!consolidatedMap.containsKey(pcId)) {
                    consolidatedMap.put(pcId, new Map<String, Object>());
                }
                consolidatedMap.get(pcId).put('Contact', mapPContact.get(pcId));
            }
            
            
            for (Id cpId : mapCP.keySet()) {
                if (!consolidatedMap.containsKey(cpId)) {
                    consolidatedMap.put(cpId, new Map<String, Object>());
                }
                consolidatedMap.get(cpId).put('Case', mapCP.get(cpId));
            }
            
            
            for (Id pfId : mapPF.keySet()) {
                if (!consolidatedMap.containsKey(pfId)) {
                    consolidatedMap.put(pfId, new Map<String, Object>());
                }
                consolidatedMap.get(pfId).put('Account', mapPF.get(pfId));
            }
            
            mapRelatedCases = new Map<id,List<Case>>();
            mapRelatedContacts = new Map<id,List<Contact>>();
            mapRelatedAddresses = new Map<id,List<ContactPointAddress>>();
            
            for (Case c : caseRecords) {
                if (!mapRelatedCases.containsKey(c.AccountId)) {
                    mapRelatedCases.put(c.AccountId, new List<Case>());
                }
                mapRelatedCases.get(c.AccountId).add(c);
            }
            
            for (Asset c : assetRecords) {
                if (!mapRelatedAssets.containsKey(c.AccountId)) {
                    mapRelatedAssets.put(c.AccountId, new List<Asset>());
                }
                mapRelatedAssets.get(c.AccountId).add(c);
            }
            
           
           
            for (Order c : salesOrderRecords) {
                if (!mapRelatedSalesOrders.containsKey(c.Patient_Inventory_Is_For__c)) {
                    mapRelatedSalesOrders.put(c.Patient_Inventory_Is_For__c, new List<Order>());
                }
                mapRelatedSalesOrders.get(c.Patient_Inventory_Is_For__c).add(c);
            }
            for (Contact con : [SELECT Id, AccountId FROM Contact WHERE AccountId IN :AccIds]) {
                if (!mapRelatedContacts.containsKey(con.AccountId)) {
                    mapRelatedContacts.put(con.AccountId, new List<Contact>());
                }
                mapRelatedContacts.get(con.AccountId).add(con);
            }
            
            for (ContactPointAddress addr : [SELECT Id, ParentId  FROM ContactPointAddress  WHERE ParentId  IN :AccIds]) {
                if (!mapRelatedAddresses.containsKey(addr.ParentId )) {
                    mapRelatedAddresses.put(addr.ParentId , new List<ContactPointAddress>());
                }
                mapRelatedAddresses.get(addr.ParentId).add(addr);
            }
            
            for (Id accId : mapRelatedCases.keySet()) {
                if (!consolidatedMap.containsKey(accId)) {
                    consolidatedMap.put(accId, new Map<String, Object>());
                }
                consolidatedMap.get(accId).put('RelatedCases', mapRelatedCases.get(accId));
            }
            
            for (Id accId : mapRelatedAssets.keySet()) {
                if (!consolidatedMap.containsKey(accId)) {
                    consolidatedMap.put(accId, new Map<String, Object>());
                }
                consolidatedMap.get(accId).put('RelatedAssets', mapRelatedCases.get(accId));
            }
            
            for (Id accId : mapRelatedSalesOrders.keySet()) {
                if (!consolidatedMap.containsKey(accId)) {
                    consolidatedMap.put(accId, new Map<String, Object>());
                }
                consolidatedMap.get(accId).put('RelatedSalesOrders', mapRelatedSalesOrders.get(accId));
            }
            
            
            for (Id accId : mapRelatedContacts.keySet()) {
                if (!consolidatedMap.containsKey(accId)) {
                    consolidatedMap.put(accId, new Map<String, Object>());
                }
                consolidatedMap.get(accId).put('RelatedContacts', mapRelatedContacts.get(accId));
            }
            
            
            for (Id accId : mapRelatedAddresses.keySet()) {
                if (!consolidatedMap.containsKey(accId)) {
                    consolidatedMap.put(accId, new Map<String, Object>());
                }
                consolidatedMap.get(accId).put('RelatedAddresses', mapRelatedAddresses.get(accId));
            }
            
            AccountconsolidatedMap.put(objAcc.id,consolidatedMap);
            
            //changedFields = consolidatedMap.get(objId);
            
            SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
            customEvent.Object_Type__c = 'Account';
            customEvent.Event_Type__c = 'Testing Performance of Platform Events';
            customEvent.RecordId__c = objAcc.Id;
            customEvent.LastModifiedByID__c = objAcc.LastModifiedByID;
            customEvent.ChangedFields__c = JSON.serialize(AccountconsolidatedMap.get(objAcc.id));
            system.debug('==customEvent=='+customEvent);
            eventsToPublish.add(customEvent);  
            
            
        }
        if (!eventsToPublish.isEmpty()) {
            EventBus.publish(eventsToPublish);
            
        }
    }  
}
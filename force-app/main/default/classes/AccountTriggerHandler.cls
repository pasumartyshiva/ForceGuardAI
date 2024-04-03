public without sharing class AccountTriggerHandler {
    public static Set<Id> setExecutedRecord = new Set<Id>();
    public static void onBeforeDelete(List<Account> records) {
        CT_GroupingSharingService.deleteGroupMembers(records);
    }

    public static void countAccount(List<Account> newList){ 
        Set<id> accountIds = new Set<id>();
        List<Account> listOfAccounts = new List<Account>();
         
        For(Account acc : newList){   
            if(acc.ParentId != null){
                accountIds.add(acc.ParentId);       
            }     
        }            
        if(!accountIds.isEmpty()){
            List<Account> listAccount = [SELECT Id, Name, Total_Child_Accounts__c, (SELECT Id FROM ChildAccounts) FROM Account WHERE Id IN :accountIds];
            For(Account acc : listAccount){
                if(acc.Contacts.size()>0)
                    acc.Total_Child_Accounts__c = acc.ChildAccounts.size();
                listOfAccounts.add(acc);
                setExecutedRecord.add(acc.Id);
            }
            if(listOfAccounts.size()>0)
                update listOfAccounts;
        } 
    }
     
    public static void countAccountUpdate(List<Account> newList,Map<Id,Account> oldMap){  
        Set<id> accountIds = new Set<id>();
        List<Account> listOfAccounts = new List<Account>();
         
        For(Account acc : newList){   
            if(!setExecutedRecord.contains(acc.Id)){
            if(acc.ParentId != null){
                accountIds.add(acc.ParentId);          
            }
            if(acc.ParentId != oldMap.get(acc.Id).ParentId){
                accountIds.add(oldMap.get(acc.Id).ParentId);  
            } 
        }

        }            
        if(!accountIds.isEmpty()){
            List<Account> listAccount = [SELECT Id, Name, Total_Child_Accounts__c, (SELECT Id FROM ChildAccounts) FROM Account WHERE Id IN :accountIds];
            For(Account acc : listAccount){
                if(acc.ChildAccounts.size()>0)
                    acc.Total_Child_Accounts__c = acc.ChildAccounts.size(); 
                listOfAccounts.add(acc);
                setExecutedRecord.add(acc.Id);
            }
            
            if(listOfAccounts.size()>0)
                update listOfAccounts; 
        }  
    }
}
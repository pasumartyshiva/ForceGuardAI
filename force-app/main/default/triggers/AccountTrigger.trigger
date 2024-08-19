trigger AccountTrigger on Account (before delete, after insert, after update, after delete, after undelete) {
    // TRIGGER REFACTORING MADE BY LUAN

    Boolean isBeforeInsert      = Trigger.isBefore && Trigger.isInsert;
    Boolean isBeforeUpdate      = Trigger.isBefore && Trigger.isUpdate;
    Boolean isBeforeDelete      = Trigger.isBefore && Trigger.isDelete;
    Boolean isBeforeUndelete    = Trigger.isBefore && Trigger.isUndelete;
    Boolean isAfterInsert       = Trigger.isAfter && Trigger.isInsert;
    Boolean isAfterUpdate       = Trigger.isAfter && Trigger.isUpdate;
    Boolean isAfterDelete       = Trigger.isAfter && Trigger.isDelete;
    Boolean isAfterUndelete     = Trigger.isAfter && Trigger.isUndelete;
    
    List<Account> accountsNotModifiedByPublicUser = getAccountsNotModifiedByPublicUser();

    if (isBeforeDelete) {
        AccountTriggerHandler.onBeforeDelete(Trigger.old);
    }
    
    if(isAfterInsert){
        AccountTriggerHandler.countAccount(Trigger.new);
    }

    if(isAfterInsert) {
        if(accountsNotModifiedByPublicUser.size() > 0){
       		platformEventsTriggerHelper.captureAndPublishChangesonInsert('Account', accountsNotModifiedByPublicUser);
        }
    }

    if(isAfterUpdate){
        Platform_Events__mdt objPE = Platform_Events__mdt.getInstance('Standard');

        AccountTriggerHandler.countAccountUpdate(Trigger.new, Trigger.oldMap);

        if(accountsNotModifiedByPublicUser.size() > 0 && objPE?.Enable__c == true){
            platformEventsTriggerHelper.captureAndPublishChanges('Account', accountsNotModifiedByPublicUser, Trigger.oldMap);
        }
        
        AccountExtFieldsSyncer.onAfterAccountUpdate(Trigger.new, Trigger.oldMap);

    	//AccountTriggerHandler.POCPE(Trigger.new);
    }

    if(isAfterDelete){
        AccountTriggerHandler.countAccount(Trigger.old);
    }

    if(isAfterUndelete){
        AccountTriggerHandler.countAccount(Trigger.new);
    }

    public static List<Account> getAccountsNotModifiedByPublicUser(){
        // Check if any record's LastModifiedById matches a user in the public group
        List<Account> accountsNotModifiedByPublicUser = new List<Account>();
        if (isAfterInsert == false && isAfterUpdate == false) {
            return accountsNotModifiedByPublicUser;
        }

        Set<Id> usersInGroupIds = Utils_User.getPublicUserIds();
        for(Account acc : Trigger.new) {
            if(usersInGroupIds.contains(acc.LastModifiedById) == false) {
                accountsNotModifiedByPublicUser.add(acc);
            }
        }

        return accountsNotModifiedByPublicUser;
    }
}

// trigger AccountTrigger on Account (before delete , after insert , after update , after delete , after undelete ) {
//     List<Account> listSR = new List<Account>();
//     Platform_Events__mdt  objPE = Platform_Events__mdt.getInstance('Standard');
//     // Retrieve the list of users in the public group
//     Group publicGroup = [SELECT Id FROM Group WHERE DeveloperName = 'Integration_Users' LIMIT 1];
//     List<User> usersInGroup = [SELECT Id FROM User WHERE Id IN (SELECT UserOrGroupId FROM GroupMember WHERE GroupId = :publicGroup.Id)];

//     // Set to store the Ids of users in the public group
//     Set<Id> usersInGroupIds = new Set<Id>();
//     for(User u : usersInGroup) {
//         usersInGroupIds.add(u.Id);
//     }

//     // Check if any record's LastModifiedById matches a user in the public group
//     if (Trigger.new != null) {
//         for(Account acc : Trigger.new) {
//             if(!usersInGroupIds.contains(acc.LastModifiedById)) {
//                 listSR.add(acc);
//             }
//         }
//     }

//     if (Trigger.isBefore) {
//         if (Trigger.isDelete) {
//             AccountTriggerHandler.onBeforeDelete(Trigger.old);
//         }
//     }
    
//     if(trigger.isAfter && (trigger.isInsert || trigger.isUndelete)){
//         AccountTriggerHandler.countAccount(trigger.new);
//     }
//     else if(trigger.isAfter && trigger.isDelete){
//         AccountTriggerHandler.countAccount(trigger.old);
//     }
//     if(trigger.isAfter && trigger.isUpdate){
//         AccountTriggerHandler.countAccountUpdate(trigger.new,trigger.oldMap);
//         if(listSR.size()>0 && objPE != null && objPE.Enable__c){
//             platformEventsTriggerHelper.captureAndPublishChanges('Account',listSR, Trigger.oldMap);
//         }
//     	//AccountTriggerHandler.POCPE(trigger.new);
//     }
    
//     if(trigger.isAfter && trigger.isInsert) {
//         if(listSR.size()>0){
//        		platformEventsTriggerHelper.captureAndPublishChangesonInsert('Account',listSR);
//         }
//     }
// }
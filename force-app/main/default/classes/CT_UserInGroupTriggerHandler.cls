public with sharing class CT_UserInGroupTriggerHandler {
    public static void onBeforeInsert(List<CT_UserinGroup__c> records) {
        CT_GroupingSharingService.validateUserInGroupUniqueness(records);
    }

    public static void onBeforeUpdate(List<CT_UserinGroup__c> records, Map<Id, CT_UserinGroup__c> oldMap) {
        CT_GroupingSharingService.preventUserChanging(records, oldMap);
    }

    public static void onBeforeDelete(List<CT_UserinGroup__c> records) {
        CT_GroupingSharingService.preventOwnerUITDeletion(records);
    }

    public static void onAfterInsert(List<CT_UserinGroup__c> records) {
        CT_GroupingSharingService.createSharesForNewUser(records);
    }

    public static void onAfterDelete(List<CT_UserinGroup__c> records) {
        CT_GroupingSharingService.deleteSharesForUser(records);
    }
}
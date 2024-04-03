public with sharing class CT_GroupMemberTriggerHandler {

    public static void onBeforeInsert(List<CT_GroupMember__c> records) {
        CT_GroupingSharingService.validateGroupMemberUniqueness(records);
    }

    public static void onBeforeUpdate(List<CT_GroupMember__c> records, Map<Id, CT_GroupMember__c> oldMap) {
        CT_GroupingSharingService.validateGroupMemberUniqueness(records, oldMap);
    }
}
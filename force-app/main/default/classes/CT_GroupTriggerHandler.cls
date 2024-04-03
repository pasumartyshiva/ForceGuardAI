public with sharing class CT_GroupTriggerHandler {

    public static void onBeforeUpdate(List<CT_Group__c> records, Map<Id, CT_Group__c> oldMap) {
        CT_GroupingSharingService.checkIfChangingObjectPossible(records, oldMap);
    }

    public static void onAfterInsert(List<CT_Group__c> records) {
        CT_GroupingSharingService.createUserInGroupForOwner(records);
    }
}
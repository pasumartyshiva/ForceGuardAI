public with sharing class FieldCoachingReportTriggerHandler {

    public static void onBeforeUpdate(List<Field_Coaching_Report__c> records, Map<Id, Field_Coaching_Report__c> oldMap) {
        HierarchySharingService.deleteSharing(records, oldMap);
    }

    public static void onAfterInsert(List<Field_Coaching_Report__c> records) {
        HierarchySharingService.createSharing(records);
    }

    public static void onAfterUpdate(List<Field_Coaching_Report__c> records, Map<Id, Field_Coaching_Report__c> oldMap) {
        HierarchySharingService.createSharing(records, oldMap);
    }

    public static void onAfterUndelete(List<Field_Coaching_Report__c> records) {
        HierarchySharingService.createSharing(records);
    }
}
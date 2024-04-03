trigger FieldCoachingReportTrigger on Field_Coaching_Report__c (before update, after insert, after update, after undelete) {
    if (Trigger.isBefore) {
        if (Trigger.isUpdate) {
            FieldCoachingReportTriggerHandler.onBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
    } if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            FieldCoachingReportTriggerHandler.onAfterInsert(Trigger.new);
        }
        if (Trigger.isUpdate) {
            FieldCoachingReportTriggerHandler.onAfterUpdate(Trigger.new, Trigger.oldMap);
        }
        if (Trigger.isUndelete) {
            FieldCoachingReportTriggerHandler.onAfterUndelete(Trigger.new);
        }
    }
}
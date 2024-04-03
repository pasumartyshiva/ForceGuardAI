trigger GroupingTrigger on CT_Group__c (before update, after insert) {
    if (Trigger.isBefore) {
        if (Trigger.isUpdate) {
            CT_GroupTriggerHandler.onBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
    }
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            CT_GroupTriggerHandler.onAfterInsert(Trigger.new);
        }
    }
}
trigger CaseTrigger on Case (before insert, after insert, after update) {
    if(trigger.isAfter && (trigger.isUpdate || trigger.isInsert)){
        CaseTriggerHandler.captureAndPublishChanges(Trigger.new, Trigger.oldMap);
    }
}
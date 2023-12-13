trigger ContactTrigger on Contact (before delete, after insert, after update) {
    if (Trigger.isBefore) {
        if (Trigger.isDelete) {
            ContactTriggerHandler.onBeforeDelete(Trigger.old);
        }
    }
    if(trigger.isAfter && (trigger.isUpdate || trigger.isInsert) ){
        contactTriggerHelper.captureAndPublishChanges(Trigger.new, Trigger.oldMap);
    }
}
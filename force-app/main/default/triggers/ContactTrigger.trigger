trigger ContactTrigger on Contact (before delete, after insert, after update) {
    if (Trigger.isBefore) {
        if (Trigger.isDelete) {
            ContactTriggerHandler.onBeforeDelete(Trigger.old);
        }
    }
    
    if(trigger.isAfter && trigger.isUpdate){
        platformEventsTriggerHelper.captureAndPublishChanges('Contact',Trigger.new, Trigger.oldMap);
    }
    if(trigger.isAfter && trigger.isInsert) {
       platformEventsTriggerHelper.captureAndPublishChangesonInsert('Contact',Trigger.new);
    }
}
trigger AccountTrigger on Account (before delete , after insert , after update , after delete , after undelete ) {
    if (Trigger.isBefore) {
        if (Trigger.isDelete) {
            AccountTriggerHandler.onBeforeDelete(Trigger.old);
        }
    }
    
    if(trigger.isAfter && (trigger.isInsert || trigger.isUndelete)){
        AccountTriggerHandler.countAccount(trigger.new);
    }
    else if(trigger.isAfter && trigger.isDelete){
        AccountTriggerHandler.countAccount(trigger.old);
    }
    if(trigger.isAfter && trigger.isUpdate){
        AccountTriggerHandler.countAccountUpdate(trigger.new,trigger.oldMap);
        platformEventsTriggerHelper.captureAndPublishChanges('Account',Trigger.new, Trigger.oldMap);
    }
    
    if(trigger.isAfter && trigger.isInsert) {
       platformEventsTriggerHelper.captureAndPublishChangesonInsert('Account',Trigger.new);
    }
    
}
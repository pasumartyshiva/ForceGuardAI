trigger OrderUpdateTrigger on Order (after insert,after update) {
    
    if(trigger.isAfter && trigger.isUpdate){
        platformEventsTriggerHelper.captureAndPublishChangesforSales(Trigger.new, Trigger.oldMap);
        
    }
    
}
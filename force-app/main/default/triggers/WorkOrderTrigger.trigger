trigger WorkOrderTrigger on WorkOrder (before insert) {
    if (Trigger.isBefore && Trigger.isInsert) {
        //WorkOrderTriggerHandler.onBeforeInsert(Trigger.new);
    }
}
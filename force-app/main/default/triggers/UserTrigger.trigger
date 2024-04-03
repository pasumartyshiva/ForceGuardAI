trigger UserTrigger on User (before update, after update) {
    if (Trigger.isBefore) {
        if (Trigger.isUpdate) {
            UserTriggerHandler.onBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
    }
    if (Trigger.isAfter) {
        if (Trigger.isUpdate) {
            UserTriggerHandler.onAfterUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}
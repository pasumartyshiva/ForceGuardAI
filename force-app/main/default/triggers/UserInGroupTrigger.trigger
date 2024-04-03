trigger UserInGroupTrigger on CT_UserinGroup__c (before insert, before update, before delete , after insert, after delete) {
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            CT_UserInGroupTriggerHandler.onBeforeInsert(Trigger.new);
        }
        if (Trigger.isUpdate) {
            CT_UserInGroupTriggerHandler.onBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
        if (Trigger.isDelete) {
            CT_UserInGroupTriggerHandler.onBeforeDelete(Trigger.old);
        }
    }
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            CT_UserInGroupTriggerHandler.onAfterInsert(Trigger.new);
        }
        if (Trigger.isDelete) {
            CT_UserInGroupTriggerHandler.onAfterDelete(Trigger.old);
        }
    }
}
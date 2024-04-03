trigger GroupMemberTrigger on CT_GroupMember__c (before insert, before update) {
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            CT_GroupMemberTriggerHandler.onBeforeInsert(Trigger.new);
        }
        if (Trigger.isUpdate) {
            CT_GroupMemberTriggerHandler.onBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}
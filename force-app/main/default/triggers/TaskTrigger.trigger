trigger TaskTrigger on Task (before update, before insert, before delete) {
    TaskTriggerHandler.beforeTask(Trigger.new, 
                                    Trigger.old,
                                    Trigger.isBefore, 
                                    Trigger.isInsert, 
                                    Trigger.isUpdate, 
                                    Trigger.isDelete);
}
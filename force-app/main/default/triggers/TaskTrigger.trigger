trigger TaskTrigger on Task (before insert, before update, before delete, after insert, after update) {
    /*  
        TaskTriggerHandler.beforeTask(Trigger.new, Trigger.old,Trigger.isBefore, Trigger.isInsert, Trigger.isUpdate, Trigger.isDelete);
    */

    Boolean isBeforeInsert = Trigger.isBefore && Trigger.isInsert;
    Boolean isBeforeUpdate = Trigger.isBefore && Trigger.isUpdate;
    Boolean isBeforeDelete = Trigger.isBefore && Trigger.isDelete;
    Boolean isAfterInsert = Trigger.isAfter && Trigger.isInsert;
    Boolean isAfterUpdate = Trigger.isAfter && Trigger.isUpdate;
    Boolean isAfterDelete = Trigger.isAfter && Trigger.isDelete;
    Boolean isLuanUser = UserInfo.getUserId() == '0056w000003geJFAAY';

    if (isBeforeInsert){
        SendNotesToBrightree.applyTaskTypeOverrides(Trigger.new);
    }

    // CREATED FOR LUAN'S TESTING
    // if (isBeforeUpdate && isLuanUser){
    //     SendNotesToBrightree.applyTaskTypeOverrides(Trigger.new);
    // }
    
    if(isAfterInsert) {
        SendNotesToBrightree.sendNotesToBrightree(Trigger.new, 'Insert');
    }
    
    if(isAfterUpdate) {
        SendNotesToBrightree.sendNotesToBrightree(Trigger.new, 'Update');
    }
}
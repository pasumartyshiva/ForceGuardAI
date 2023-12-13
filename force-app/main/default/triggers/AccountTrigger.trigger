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
    }
    
    if(trigger.isAfter && (trigger.isUpdate || trigger.isInsert) ){
        Id patientRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Patient').getRecordTypeId();
        list<id> Ids = new list<id>();
        for(Account Acc: trigger.new){
            Ids.add(acc.recordtypeid);
        }
        if(Ids.contains(patientRecordTypeId)){
            AccountTriggerHelper.captureAndPublishChanges(Trigger.new, Trigger.oldMap);
        }
        
    }
}
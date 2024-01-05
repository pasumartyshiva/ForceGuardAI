trigger CaseTrigger on Case (before insert, after insert, after update) {
    if(trigger.isAfter && trigger.isUpdate){
        for(Case objCase: trigger.new){
            Case oldrecord = Trigger.oldMap.get(objCase.Id);
            if(objCase.End_of_Use_Date__c!=null &&  oldrecord.End_of_Use_Date__c!=objCase.End_of_Use_Date__c){
                platformEventsTriggerHelper.captureEOUChanges('Case',Trigger.new, Trigger.oldMap);
            }
        }
        
        platformEventsTriggerHelper.captureAndPublishChanges('Case',Trigger.new, Trigger.oldMap);
    }
    if(trigger.isAfter && trigger.isInsert) {
       platformEventsTriggerHelper.captureAndPublishChangesonInsert('Case',Trigger.new);
    }
}
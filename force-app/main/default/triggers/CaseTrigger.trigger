trigger CaseTrigger on Case (before insert, after insert, after update) {
    List<Case> newRecords = new List<Case> ();
    if(trigger.isAfter && trigger.isUpdate){
        for(Case objCase: trigger.new){
            Case oldrecord = Trigger.oldMap.get(objCase.Id);
            if(objCase.End_of_Use_Date__c!=null &&  oldrecord.End_of_Use_Date__c!=objCase.End_of_Use_Date__c){
                newRecords.add(objCase);
            }
        }
        if(newRecords.size()>0){
            platformEventsTriggerHelper.captureEOUChanges('Case',newRecords, Trigger.oldMap);
        }else{
            platformEventsTriggerHelper.captureAndPublishChanges('Case',Trigger.new, Trigger.oldMap);
        }
    }
    if(trigger.isAfter && trigger.isInsert) {
       platformEventsTriggerHelper.captureAndPublishChangesonInsert('Case',Trigger.new);
    }
}
trigger MemberPlanTrigger on MemberPlan (after insert , after update ) {
    
    if(trigger.isAfter && trigger.isUpdate){
        platformEventsTriggerHelper.captureAndPublishChanges('MemberPlan',Trigger.new, Trigger.oldMap);
        MemberPlanTriggerHandler.updateCaseRecords(Trigger.new);
    }
    
    if(trigger.isAfter && trigger.isInsert) {
       platformEventsTriggerHelper.captureAndPublishChangesonInsert('MemberPlan',Trigger.new);
          MemberPlanTriggerHandler.updateCaseRecords(Trigger.new);
    } 
}
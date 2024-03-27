trigger WorkOrderTrigger on WorkOrder (before insert, after update) {
    if (Trigger.isBefore && Trigger.isInsert) {
        WorkOrderTriggerHandler.onBeforeInsert(Trigger.new);
    }
    
    if(Trigger.isUpdate && Trigger.isAfter)
    {
    list<Id> serviceResourceIds= new list<Id>();   
    for (WorkOrder WO: Trigger.new) {
    WorkOrder oldWO = Trigger.oldMap.get(WO.ID);

    if (WO.Fee_for_Service__c != oldWO.Fee_for_Service__c)
    {
       serviceResourceIds.add(WO.Assigned_Resource__c);
    }
       
    }
         if(serviceResourceIds.size()>0)
        {
          list<ServiceResource> activeSRs= [Select Id,Weekly_Activity_Count__c from ServiceResource where  Id in :serviceResourceIds];
          WeeklyActivityCalculationImplement calculateActivity= new WeeklyActivityCalculationImplement();
          calculateActivity.WeeklyActivityCalulationOperation(activeSRs);
        }
}
}
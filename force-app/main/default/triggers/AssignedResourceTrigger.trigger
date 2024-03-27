trigger AssignedResourceTrigger on AssignedResource (after insert,after update, after delete) 
{
 
    list<Id> serviceResourceIds= new list<Id>();
  
    if (Trigger.isAfter && Trigger.isDelete)
    {
        AssignedResourceTriggerHandler.updateSAFields(Trigger.old);
        for (AssignedResource assignedResource : Trigger.old)
        {
            serviceResourceIds.add(assignedResource.ServiceResourceId);
        }
    }
    else
    {
        if(Trigger.isInsert)
        {
          for (AssignedResource assignedResource : Trigger.new) 
          {
            serviceResourceIds.add(assignedResource.ServiceResourceId);
          }
        }
        else
        {
          for (AssignedResource assignedResource : Trigger.new) 
          {
            serviceResourceIds.add(assignedResource.ServiceResourceId);
          } 
            for (AssignedResource assignedResource : Trigger.old) 
          {
              if(!serviceResourceIds.contains(assignedResource.ServiceResourceId))
              {
                  serviceResourceIds.add(assignedResource.ServiceResourceId);
              }
          }
        }
        AssignedResourceTriggerHandler.updateSAFields(Trigger.new); 
    }
    
    list<ServiceResource> activeSRs= [Select Id,Weekly_Activity_Count__c from ServiceResource where  Id in :serviceResourceIds];
     WeeklyActivityCalculationImplement calculateActivity= new WeeklyActivityCalculationImplement();
    calculateActivity.WeeklyActivityCalulationOperation(activeSRs);


}
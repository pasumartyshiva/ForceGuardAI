trigger AssignedResourceTrigger on AssignedResource (after insert,after update, after delete) 
{
    
    if (Trigger.isAfter && Trigger.isDelete)
    {
        AssignedResourceTriggerHandler.updateSAFields(Trigger.old);
    }
    else
       AssignedResourceTriggerHandler.updateSAFields(Trigger.new); 
}
trigger OpportunityContactRoleTrigger on OpportunityContactRole (before insert) {
    
    If(Trigger.isbefore &&(Trigger.isInsert ||Trigger.isUpdate)){
     OpportunityContactRoleTriggerHelper.preventDuplicate(Trigger.new);
    }

}
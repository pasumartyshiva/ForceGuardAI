trigger DepartmentTrigger on Department__c (before insert) {
        DepartmentTriggerHandler.beforeInsert(Trigger.new, 
            Trigger.isBefore, 
            Trigger.isInsert);
}
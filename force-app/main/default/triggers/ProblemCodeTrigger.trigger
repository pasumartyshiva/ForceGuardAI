/**
 * Created by carljudge on 22.05.2024.
 */

trigger ProblemCodeTrigger on Problem_Code__c (after insert, after update, after delete, after undelete) {
    if (Trigger.isAfter) {
        if (Trigger.isInsert) ProblemCodeTriggerHandler.onAfterInsert(Trigger.new);
        if (Trigger.isUpdate) ProblemCodeTriggerHandler.onAfterUpdate(Trigger.new, Trigger.oldMap);
        if (Trigger.isDelete) ProblemCodeTriggerHandler.onAfterDelete(Trigger.old);
        if (Trigger.isUndelete) ProblemCodeTriggerHandler.onAfterUndelete(Trigger.new);
    }
}
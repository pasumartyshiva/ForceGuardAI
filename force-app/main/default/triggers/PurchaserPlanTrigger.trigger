trigger PurchaserPlanTrigger on PurchaserPlan (after insert, after update) {

    if (Trigger.isAfter && Trigger.isInsert) {
        PurchaserPlannerTriggerHandler.sendPayerInformationOnInsert(Trigger.new);
    }

    if (Trigger.isAfter && Trigger.isUpdate) {
        PurchaserPlannerTriggerHandler.sendPayerInformationOnUpdate(Trigger.new, Trigger.oldMap);
    }

}
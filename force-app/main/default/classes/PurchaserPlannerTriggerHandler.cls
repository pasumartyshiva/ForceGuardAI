public class PurchaserPlannerTriggerHandler {
    
    public static void sendPayerInformationOnInsert(List<PurchaserPlan> newRecords) {
        List<PurchaserPlan> plansWithBTInstanceChecked = new List<PurchaserPlan>();
        for (PurchaserPlan purchaserPlan : newRecords) {
            if (purchaserPlan.LV_Brightree__c || purchaserPlan.CDx_Brightree__c) {
                plansWithBTInstanceChecked.add(purchaserPlan);
            }
        }
        sendEvents(plansWithBTInstanceChecked, 'Insert');
    }

    public static void sendPayerInformationOnUpdate(List<PurchaserPlan> newRecords, Map<Id, PurchaserPlan> oldRecords) {
        List<PurchaserPlan> plansWithBTInstanceChecked = new List<PurchaserPlan>();
        for (PurchaserPlan purchaserPlan : newRecords) {
            if (
                (oldRecords.get(purchaserPlan.Id).LV_Brightree__c != purchaserPlan.LV_Brightree__c && purchaserPlan.LV_Brightree__c) || 
                (oldRecords.get(purchaserPlan.Id).CDx_Brightree__c != purchaserPlan.CDx_Brightree__c && purchaserPlan.CDx_Brightree__c)
            ) {
                plansWithBTInstanceChecked.add(purchaserPlan);
            }
        }
        sendEvents(plansWithBTInstanceChecked, 'Update');
    }

    private static void sendEvents(List<PurchaserPlan> purchaserPlans, String eventType) {
        BrightreeEventsCreatorContext eventsCreatorContext = new BrightreeEventsCreatorContext();
        eventsCreatorContext.setStrategy(new BrightreeEventsCreatorPurchPlanImpl(eventType));
        eventsCreatorContext.sendEvents(purchaserPlans);
    }

}
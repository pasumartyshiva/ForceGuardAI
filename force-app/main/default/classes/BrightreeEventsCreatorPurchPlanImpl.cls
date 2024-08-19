/**
 * BrightreeEventsCreatorPurchPlanImpl class implements the IBrightreeEventsCreator interface
 * and is responsible for preparing events based on a list of PurchaserPlans.
 */
public class BrightreeEventsCreatorPurchPlanImpl implements IBrightreeEventsCreator {

    private String eventType;

    /**
     * Constructor for BrightreeEventsCreatorPurchPlanImpl class.
     * 
     * @param eventType The type of event.
     */
    public BrightreeEventsCreatorPurchPlanImpl(String eventType) {
        this.eventType = eventType;
    }
    
    /**
     * prepareEvents method prepares SalesforceUpdates__e events based on the provided list of PurchaserPlans.
     * 
     * @param purchaserPlans The list of PurchaserPlans to process.
     * @return A list of SalesforceUpdates__e events.
     */
    public List<SalesforceUpdates__e> prepareEvents(List<PurchaserPlan> purchaserPlans) {
        List<SalesforceUpdates__e> publishingEvents = new List<SalesforceUpdates__e>();
        for (PurchaserPlan purchaserPlan : purchaserPlans) {
            SalesforceUpdates__e event = new SalesforceUpdates__e();
            event.ChangedFields__c = JSON.serialize(purchaserPlan);
            event.RecordId__c = purchaserPlan.Id;
            event.Event_Type__c = eventType + ' Purchaser Plan to Brightree';
            event.Object_Type__c = 'PurchaserPlan';
            event.External_Ids__c = buildExternalIds(purchaserPlan);

            publishingEvents.add(event);
        }

        return publishingEvents;
    }

    /**
     * buildExternalIds method constructs the external IDs JSON for a PurchaserPlan.
     * 
     * @param purchaserPlan The PurchaserPlan object.
     * @return A JSON string representing the external IDs.
     */
    private String buildExternalIds(PurchaserPlan purchaserPlan) {
        Map<String, Object> externalIds = new Map<String, Object>();
        externalIds.put('BT_LV_Payer_Id__c', purchaserPlan.BT_LV_Payer_Id__c);
        externalIds.put('Brightree_Payer_Id_CDx__c', purchaserPlan.Brightree_Payer_Id_CDx__c);
        return JSON.serialize(externalIds);
    }
}
/**
 * Implementation class for creating Salesforce platform events related to Brightree EOrders.
 */
public class BrightreeEventsCreatorEOrderImpl implements IBrightreeEventsCreator {

    /**
     * Prepares Salesforce platform events based on new Case records.
     * 
     * @param newCases List of Case records for which events need to be prepared.
     * @return List of SalesforceUpdates__e events prepared for publishing.
     */
    public List<SalesforceUpdates__e> prepareEvents(List<Case> newCases) {
        List<SalesforceUpdates__e> publishingEvents = new List<SalesforceUpdates__e>();
        
        for (Case newCase : newCases) {
            SalesforceUpdates__e customEvent = new SalesforceUpdates__e();
            customEvent.Object_Type__c = 'Case';
            customEvent.Event_Type__c = 'ZPM Eorder Received'; 
            customEvent.RecordId__c = newCase.Id;
            customEvent.ChangedFields__c = buildPayload(newCase);

            publishingEvents.add(customEvent);
        }

        return publishingEvents;
    }
    
    /**
     * Builds the payload for a Salesforce platform event based on the provided Case record.
     * 
     * @param newCase The Case record for which the payload is built.
     * @return String containing the JSON serialized payload.
     */
    private String buildPayload(Case newCase) {
        Map<String, String> result = new Map<String, String>();
        result.put('WorkstationID', newCase.Workstation_Id__c);
        result.put('EOrderStatus', 'Zoll Accepted');

        return JSON.serialize(result);
    }
}
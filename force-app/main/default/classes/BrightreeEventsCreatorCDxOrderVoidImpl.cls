/**
 * This class implements the IBrightreeEventsCreator interface and provides
 * functionality for creating SalesforceUpdate events when a Case is voided.
 */
public class BrightreeEventsCreatorCDxOrderVoidImpl implements IBrightreeEventsCreator {
    
    /**
     * Prepares a list of SalesforceUpdates__e events for the given list of Cases.
     *
     * @param newCases A list of Case objects for which to prepare events.
     * @return A list of SalesforceUpdates__e events.
     */
    public List<SalesforceUpdates__e> prepareEvents(List<Case> newCases) {
        List<SalesforceUpdates__e> publishingEvents = new List<SalesforceUpdates__e>();
        
        for (Case newCase : newCases) {
            SalesforceUpdates__e customEvent = new SalesforceUpdates__e();
            customEvent.Object_Type__c = 'Case';
            customEvent.Event_Type__c = 'CDx Salesorder Void'; 
            customEvent.RecordId__c = newCase.Id;
            customEvent.ChangedFields__c = buildPayload(newCase);

            publishingEvents.add(customEvent);
        }

        return publishingEvents;
    }

    /**
     * Builds a JSON payload for a given Case.
     *
     * @param newCase The Case for which to build the payload.
     * @return A string containing the JSON payload.
     */
    private String buildPayload(Case newCase) {
        Map<String, String> result = new Map<String, String>();
        result.put('BTSalesOrderId', newCase.BrightreeSalesOrderID__c);
        result.put('BTPTKey', newCase.BrightreePTKey__c);
        result.put('EventDateTime', newCase.LastModifiedDate.format('yyyy-MM-dd\'T\'HH:mm:ss'));

        return JSON.serialize(result);
    }
}
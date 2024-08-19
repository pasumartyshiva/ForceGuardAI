/**
 * Implementation of the IBrightreeEventsCreator interface.
 * This class is responsible for creating Salesforce update events for new cases.
 */
public class BrightreeEventsCreatorQOImpl implements IBrightreeEventsCreator {

    /**
     * Prepares a list of Salesforce update events for the given list of new cases.
     *
     * @param newCases List of new Case records.
     * @return List of SalesforceUpdates__e events.
     */
    public List<SalesforceUpdates__e> prepareEvents(List<Case> newCases) {
        List<SalesforceUpdates__e> publishingEvents = new List<SalesforceUpdates__e>();

        Set<Id> casesIds = (new Map<Id, Case> (newCases)).keySet();
        List<Case> casesWithPatientInfo = [
            SELECT Id, Patient__r.ZNumber__c, Second_Use_Notes__c
            FROM Case
            WHERE Id IN :casesIds
        ];
        
        for (Case newCase : casesWithPatientInfo) {
            SalesforceUpdates__e customEvent = new SalesforceUpdates__e();
            customEvent.Object_Type__c = 'Case';
            customEvent.Event_Type__c = 'Quick Order Created'; 
            customEvent.RecordId__c = newCase.Id;
            customEvent.ChangedFields__c = buildPayload(newCase);

            publishingEvents.add(customEvent);
        }

        return publishingEvents;
    }

    /**
     * Builds a JSON payload with the relevant fields from the given Case record.
     *
     * @param newCase The Case record to extract fields from.
     * @return JSON string representing the payload.
     */
    private String buildPayload(Case newCase) {
        Map<String, String> result = new Map<String, String>();
        result.put('ZNumber', newCase.Patient__r?.ZNumber__c);
        result.put('SecondUseNotes', newCase.Second_Use_Notes__c);

        return JSON.serialize(result);
    }

}
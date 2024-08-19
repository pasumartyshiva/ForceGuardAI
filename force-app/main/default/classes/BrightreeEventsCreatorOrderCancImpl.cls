public class BrightreeEventsCreatorOrderCancImpl implements IBrightreeEventsCreator {
    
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

    private String buildPayload(Case newCase) {
        Map<String, String> result = new Map<String, String>();
        result.put('BTSalesOrderId', newCase.BrightreeSalesOrderID__c);
        result.put('BTPTKey', newCase.BrightreePTKey__c);
        result.put('EventDateTime', newCase.LastModifiedDate.format('yyyy-MM-dd\'T\'HH:mm:ss'));

        return JSON.serialize(result);
    }
    
}
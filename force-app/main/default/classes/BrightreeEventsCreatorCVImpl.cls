/**
 * BrightreeEventsCreatorCVImpl class is responsible for preparing Salesforce event records
 * based on incoming ContentVersion documents. It extracts relevant information from associated
 * records and constructs custom events for publishing.
 */
public class BrightreeEventsCreatorCVImpl implements IBrightreeEventsCreator {
    
    /**
     * prepareEvents method prepares SalesforceUpdates__e events based on incoming ContentVersion documents.
     * It extracts relevant information from associated records and constructs custom events for publishing.
     * 
     * @param documents List of ContentVersion documents for which events need to be prepared.
     * @return List of SalesforceUpdates__e events prepared for publishing.
     */
    public List<SalesforceUpdates__e> prepareEvents(List<ContentVersion> documents) {

        // if (
        //     sObjectDocumentWasPublishedOn == 'Case' || 
        //     sObjectDocumentWasPublishedOn == 'Account' ||
        //     sObjectDocumentWasPublishedOn == 'Contact'
        // ) {

        Map<Id, Case> caseMap = getCaseMap(documents);
        List<SalesforceUpdates__e> events = new List<SalesforceUpdates__e>();
        for (ContentVersion document : documents) {
            String sObjectDocumentWasPublishedOn = document.FirstPublishLocationId?.getSObjectType().getDescribe().getName();

            if (sObjectDocumentWasPublishedOn.toLowerCase() == ('Mobile_File_Uploads__c').toLowerCase()) {
                continue;
            }

            System.debug(document);
            System.debug(document.Document_Class__c);

            DocumentPayload payload = new DocumentPayload();
                payload.ContentVersionId = document.Id;
                payload.DocumentClass = document.Document_Class__c;
                payload.FileName = document.PathOnClient;
                payload.UploaderId = document.CreatedById;
                payload.FileExtension = document.FileExtension;

                if (sObjectDocumentWasPublishedOn == 'Case'){
                    payload.CaseId = document.FirstPublishLocationId;
                    payload.AccountId = caseMap?.get(document.FirstPublishLocationId)?.AccountId;
                }
                if (sObjectDocumentWasPublishedOn == 'Account'){
                    payload.AccountId = document.FirstPublishLocationId;
                }

            System.debug(payload);

            SalesforceUpdates__e event = new SalesforceUpdates__e();
                event.ChangedFields__c = JSON.serialize(payload);
                event.RecordId__c = document.Id;
                event.Event_Type__c = 'Content Version Insert';
                event.Object_Type__c = 'ContentVersion';
                event.RelatedRecordDetails__c = document.FirstPublishLocationId;
            events.add(event);
        }

        return events;
    }

    private Map<Id, Case> getCaseMap(List<ContentVersion> documents) {
        List<Id> caseIds = new List<Id>();
        Map<Id, Case> caseMap;
        for (ContentVersion document : documents) {
            String sObjectDocumentWasPublishedOn = document.FirstPublishLocationId?.getSObjectType().getDescribe().getName();
            if (sObjectDocumentWasPublishedOn == 'Case'){
                caseIds.add(document.FirstPublishLocationId);
            }
        }
        if (!caseIds.isEmpty()) caseMap = new Map<Id, Case>([SELECT Id, AccountId FROM Case WHERE Id IN :caseIds]);
        return caseMap;
    }

    /**
     * DocumentPayload inner class represents the payload structure for ContentVersion document events.
     */
    private class DocumentPayload {
        String ContentVersionId;
        String DocumentClass;
        String FileExtension;
        String FileName;
        String UploaderId;
        String CaseId;
        String AccountId;
        // ADD CASE ID AND PATIENT(ACCOUNT) ID
    }

}
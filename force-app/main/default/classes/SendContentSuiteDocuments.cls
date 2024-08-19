public class SendContentSuiteDocuments {
    
    @InvocableMethod(label='Send Docs to Brightree')
    public static void publishDocsToEvent(List<Id> contentSuiteIds) {
        
        List<Content_Suite_Documents__c> documents = [
            SELECT Id, Category__c, Content_suite_ID__c, File_Extension__c, Name, Order__r.Service_Type__c,
                is_Document_Sent__c, Patient__c, Patient__r.BrightreePTKeyLV__c, Patient__r.BrightreePTKey__c,
                Patient__r.ZOLL_Patient_Id__c
            FROM Content_Suite_Documents__c 
            WHERE Id =: contentSuiteIds[0]
        ];
        
        Boolean isLifeVest = false;
        Content_Suite_Documents__c document;
        String lifeVest = 'LifeVest';
        
        Map<String, String> payload = new Map<String, String>();
        if (!documents.isEmpty()) {
            document = documents[0];
            payload = createPayloadFromDocument(document);
            isLifeVest = document.Order__r.Service_Type__c == lifeVest;
        } else {
            payload.put('Content Suite Documents', 'NO VALUE');
        }
        
        String json = JSON.serialize(payload);
        
        SalesforceUpdates__e event = new SalesforceUpdates__e();
            event.ChangedFields__c = json;
            event.RecordId__c = document.Id;
            event.Event_Type__c = isLifeVest ? 'Send to Brightree LV' : 'Send to Brightree CDx';
            event.Object_Type__c = 'Content_Suite_Documents__c';
            event.RelatedRecordDetails__c = document.Patient__c;
        
        try {
            if (document.is_Document_Sent__c == false) {
                List<Database.SaveResult> results = EventBus.publish(new List<SalesforceUpdates__e>{event});
                System.debug(results);
                document.is_Document_Sent__c = true;
                Error_Log__c errorLog = new Error_Log__c ();
            errorLog.StackTrace__c = String.valueOf(payload);
                update document; 
            } 
        } catch (Exception e) {
            Error_Log__c errorLog = new Error_Log__c ();
            errorLog.StackTrace__c = String.valueOf(e.getCause());
        }
    }

    public static Map<String, String> createPayloadFromDocument(Content_Suite_Documents__c document) {
        Map<String, String> payload = new Map<String, String>();
            payload.put('Order__r.Service_Type__c',     document.Order__r.Service_Type__c);
            payload.put('DocumentTypeString',           document.Category__c);
            payload.put('CSId',                         document.Content_suite_ID__c);
            payload.put('File_Extension__c',            document.File_Extension__c);

            if (document.Order__r.Service_Type__c == 'LifeVest') {
                payload.put('PatientId',                document.Patient__r.BrightreePTKeyLV__c);
            } else {
                payload.put('PatientId',                document.Patient__r.BrightreePTKey__c);
            }

            payload.put('ExternalID', document.Patient__r.ZOLL_Patient_Id__c);
            payload.put('FileName', document.Name);
        return payload;
    }
}
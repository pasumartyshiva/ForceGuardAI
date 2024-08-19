public class SendContentVersionToBrightree {
    private static final String BLANK_CLASS = 'Blank Insurance Document';

    public static void publishDocumentToBrightree(List<ContentVersion> documents, Map<Id, ContentVersion> oldMap) {
        List<ContentVersion> docsToSend = new List<ContentVersion>();
        for (ContentVersion newDoc : documents) {
            ContentVersion oldDoc = oldMap?.get(newDoc.Id);
            Boolean runOnInsert = oldDoc == null && isDocSendable(newDoc);
            Boolean runOnUpdate = oldDoc != null && isDocSendable(newDoc) && !isDocSendable(oldDoc);

            if (runOnInsert || runOnUpdate) {
                docsToSend.add(newDoc);
            }
        }

        if (!docsToSend.isEmpty()) {
            BrightreeEventsCreatorContext eventsCreatorContext = new BrightreeEventsCreatorContext();
            eventsCreatorContext.setStrategy(new BrightreeEventsCreatorCVImpl());
            eventsCreatorContext.sendEvents(documents);
        }
    }

    private static Boolean isDocSendable(ContentVersion doc) {
        return doc.Document_Class__c != null && doc.Document_Class__c != BLANK_CLASS;
    }
    
}
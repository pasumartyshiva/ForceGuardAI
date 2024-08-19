/**
 * BrightreeCommentsTriggerHandler class provides functionality to publish Brightree comments.
 */
public class BrightreeCommentsTriggerHandler {
    
    /**
     * publishBTComments method publishes Brightree comments.
     * 
     * @param btComments The list of Brightree_Comments__c objects to publish.
     */
    public static void publishBTComments(List<Brightree_Comments__c> btComments) {
        BrightreeEventsCreatorContext eventsCreatorContext = new BrightreeEventsCreatorContext();
        eventsCreatorContext.setStrategy(new BrightreeEventsCreatorBTCommentsImpl());
        eventsCreatorContext.sendEvents(btComments);
    }
    
}
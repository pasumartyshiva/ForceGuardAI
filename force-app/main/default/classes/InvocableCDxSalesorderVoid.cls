/**
 * This class provides an invocable method for sending CDx Salesorder Void events.
 */
public class InvocableCDxSalesorderVoid {
    
    /**
     * Sends CDx Salesorder Void events for the given list of Cases.
     *
     * @param cases A list of Case objects for which to send events.
     * This method is invocable and can be used in Salesforce Flows.
     */
    @InvocableMethod(label='CDx Salesorder Void' category='Case')
    public static void sendCDxSalesorderVoidEvents(List<Case> cases) {
        BrightreeEventsCreatorContext eventsCreatorContext = new BrightreeEventsCreatorContext();
        eventsCreatorContext.setStrategy(new BrightreeEventsCreatorCDxOrderVoidImpl());
        eventsCreatorContext.sendEvents(cases);
    } 
}
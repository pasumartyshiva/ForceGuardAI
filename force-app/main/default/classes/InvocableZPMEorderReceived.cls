/**
 * Invocable class for sending ZPM EOrder Received events based on Case records.
 * This class utilizes a strategy pattern to delegate event creation to an implementation class.
 */
public class InvocableZPMEorderReceived {
    
    /**
     * Invocable method to send ZPM EOrder Received events for a list of Case records.
     * 
     * @param cases List of Case records for which events are sent.
     */
    @InvocableMethod(label='ZPM EOrder Received' category='Case')
    public static void sendZPMEorderReceivedEvents(List<Case> cases) {
        BrightreeEventsCreatorContext eventsCreatorContext = new BrightreeEventsCreatorContext();
        eventsCreatorContext.setStrategy(new BrightreeEventsCreatorEOrderImpl());
        eventsCreatorContext.sendEvents(cases);
    } 
    
}
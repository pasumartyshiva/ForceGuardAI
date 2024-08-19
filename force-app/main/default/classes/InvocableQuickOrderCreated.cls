/**
 * Invocable class to handle the creation of quick order items.
 */
public class InvocableQuickOrderCreated {

    /**
     * Invocable method to send an event when a quick order is created.
     *
     * @param cases List of Case records for which the quick order item is created.
     */
    @InvocableMethod(label='Quick Order Item Created' description='Send event when quick order is created')
    public static void quickOrderItemCreated(List<Case> cases) {
        BrightreeEventsCreatorContext eventsCreatorContext = new BrightreeEventsCreatorContext();
        eventsCreatorContext.setStrategy(new BrightreeEventsCreatorQOImpl());
        eventsCreatorContext.sendEvents(cases);
    }
    
}
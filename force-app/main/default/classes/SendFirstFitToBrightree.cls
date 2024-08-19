/**
 * SendFirstFitToBrightree class provides a method for publishing first fit information to Brightree.
 */
public class SendFirstFitToBrightree {
    
    /**
     * publishFirstFit method sends first fit information to Brightree.
     * 
     * @param workOrderIds The list of WorkOrder record IDs representing the first fit information to be sent to Brightree.
     */
    @InvocableMethod(label='Send First Fit to Brightree')
    public static void publishFirstFit(List<Id> workOrderIds) {
        List<WorkOrder> workOrders = [
            SELECT Id, Fitting_Completed_Date_Time__c, Missed_SLA_Reason__c, CaseId, Account.ZNumber__c, Account.BrightreePTKeyLV__c, Case.WIP_State__c
            FROM WorkOrder 
            WHERE Id IN :workOrderIds
        ];
        
        BrightreeEventsCreatorContext eventsCreatorContext = new BrightreeEventsCreatorContext();
        eventsCreatorContext.setStrategy(new BrightreeEventsCreatorFirstFitImpl());
        eventsCreatorContext.sendEvents(workOrders);
    }
}
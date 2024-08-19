/**
 * BrightreeEventsCreatorFirstFitImpl class implements the IBrightreeEventsCreator interface
 * and is responsible for preparing events based on a list of WorkOrders.
 */
public class BrightreeEventsCreatorFirstFitImpl implements IBrightreeEventsCreator {
    
    /**
     * prepareEvents method prepares SalesforceUpdates__e events based on the provided list of WorkOrders.
     * 
     * @param workOrders The list of WorkOrders to process.
     * @return A list of SalesforceUpdates__e events.
     */
    public List<SalesforceUpdates__e> prepareEvents(List<WorkOrder> workOrders) {
        Set<String> workOrdersMissedReasons = new Set<String>();
        Set<String> workOrdersWIPStates = new Set<String>();
        
        for (WorkOrder workOrder : workOrders) {
            if (workOrder.Missed_SLA_Reason__c != null) {
                workOrdersMissedReasons.add(workOrder.Missed_SLA_Reason__c);
            }
            if (workOrder.Case?.WIP_State__c != null) {
                workOrdersWIPStates.add(workOrder.Case.WIP_State__c);
            }
        }

        List<Missed_2x2_Reasons_Mapping__mdt> missedReasons = [
            SELECT Label, Brightree_Id__c 
            FROM Missed_2x2_Reasons_Mapping__mdt 
            WHERE Label IN :workOrdersMissedReasons 
        ];
        Map<string, String> brightreeValueToMissedReason = new Map<string, String>();
        for (Missed_2x2_Reasons_Mapping__mdt missedReason : missedReasons) {
            brightreeValueToMissedReason.put(missedReason.Label, missedReason.Brightree_Id__c);
        }

        List<WIP_State_Mapping__mdt> wipStates = [
            SELECT Label, Brightree_Value__c
            FROM WIP_State_Mapping__mdt
            WHERE Label IN :workOrdersWIPStates
            LIMIT 1
        ];
        Map<string, String> brightreeValueToWipState = new Map<string, String>();
        for (WIP_State_Mapping__mdt wipState : wipStates) {
            brightreeValueToWipState.put(wipState.Label, wipState.Brightree_Value__c);
        }

        List<SalesforceUpdates__e> publishingEvents = new List<SalesforceUpdates__e>();
        for (WorkOrder workOrder : workOrders) {
            FirstFitPayload payload = new FirstFitPayload();
            payload.Znumber = workOrder.Account.ZNumber__c;
            payload.BrightreePatientKey = workOrder.Account.BrightreePTKeyLV__c != null ? Integer.valueOf(workOrder.Account.BrightreePTKeyLV__c) : null;
            payload.FittingCompleteDate = workOrder.Fitting_Completed_Date_Time__c;
            payload.FittingLogDate = System.now();

            payload.Missed2x2ReasonId = workOrder.Missed_SLA_Reason__c != null && brightreeValueToMissedReason.get(workOrder.Missed_SLA_Reason__c) != null ? 
                Integer.valueOf(brightreeValueToMissedReason.get(workOrder.Missed_SLA_Reason__c)) : null;
            payload.WipState = workOrder.Case?.WIP_State__c != null && brightreeValueToWipState.get(workOrder.Case.WIP_State__c) != null ? 
                Integer.valueOf(brightreeValueToWipState.get(workOrder.Case.WIP_State__c)) : null;

            SalesforceUpdates__e event = new SalesforceUpdates__e();
            event.ChangedFields__c = JSON.serialize(payload);
            event.RecordId__c = workOrder.Id;
            event.Event_Type__c = 'First Fit';
            event.Object_Type__c = 'WorkOrder';
            event.RelatedRecordDetails__c = workOrder.CaseId;

            publishingEvents.add(event);
        }

        return publishingEvents;
    }

    /**
     * Inner class FirstFitPayload represents the payload structure for the 'First Fit' event.
     */
    private class FirstFitPayload {
        String Znumber;
        Integer BrightreePatientKey;
        Datetime FittingCompleteDate;
        Integer Missed2x2ReasonId; 
        Datetime FittingLogDate;
        Integer WipState;
    }
    
}
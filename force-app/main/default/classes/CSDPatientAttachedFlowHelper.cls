public with sharing class CSDPatientAttachedFlowHelper {
    @InvocableMethod(Label = 'Has Welcome Kit' Category = 'Case')
    public static List<Boolean> hasWelcomeKit(List<Id> caseIds) {
        Set<Id> hasWelcomeKitIds = new Set<Id>();
        for (OrderItem item : [
            SELECT Order.Order__c
            FROM OrderItem
            WHERE Order.Order__c IN :caseIds
            AND Product2.Name LIKE '%Welcome Kit%'
        ]) {
            hasWelcomeKitIds.add(item.Order.Order__c);
        }

        List<Boolean> results = new List<Boolean>();
        for (Id caseId : caseIds) {
            results.add(hasWelcomeKitIds.contains(caseId));
        }
        return results;
    }
}
public with sharing class OpportunityTriggerHandler {

    public static void onAfterInsert(List<Opportunity> records) {
        OpportunityTriggerHandlerService.createNewStageTrackings(records);
    }

    public static void onAfterUpdate(List<Opportunity> records, Map<Id, Opportunity> oldMap) {
        OpportunityTriggerHandlerService.updateStageTrackings(records, oldMap);
    }
}
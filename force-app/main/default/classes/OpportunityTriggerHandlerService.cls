public with sharing class OpportunityTriggerHandlerService {

    private static final Filter FILTER = new Filter();

    public static void createNewStageTrackings(List<Opportunity> opps) {
        insert OpportunityTriggerHandlerService.fillNewStageTrackings(opps);
    }

    public static List<CT_StageTracking__c> fillNewStageTrackings(List<Opportunity> opps) {
        List<CT_StageTracking__c> stageTrackings = new List<CT_StageTracking__c>();
        for (Opportunity opp : opps) {
            stageTrackings.add(
                    new CT_StageTracking__c(
                            CT_Opportunity__c = opp.Id,
                            CT_StageName__c = opp.StageName,
                            CT_StartDateTime__c = Datetime.now()
                    )
            );
        }
        return stageTrackings;
    }

    public static void updateStageTrackings(List<Opportunity> records, Map<Id, Opportunity> oldMap) {
        List<Opportunity> oppsWithChangedStatus = FILTER.getOppsWithChangedStatus(oldMap, records);

        update fillEndDateTimeOnLastRelatedStageTracking(records);
        insert fillNewStageTrackings(oppsWithChangedStatus);
    }

    public static List<CT_StageTracking__c> fillEndDateTimeOnLastRelatedStageTracking(List<Opportunity> opps) {
        List<CT_StageTracking__c> stageTrackingsToUpdate = new List<CT_StageTracking__c>();
        for (Opportunity opp : OpportunitySelector.byIdsNewestRelatedStageTracking(opps)) {
            if (!opp.Strage_Trackings__r.isEmpty()) {
                opp.Strage_Trackings__r[0].CT_EndDateTime__c = Datetime.now();
                stageTrackingsToUpdate.add(opp.Strage_Trackings__r[0]);
            }
        }
        return stageTrackingsToUpdate;
    }

    private inherited sharing class Filter {

        private List<Opportunity> getOppsWithChangedStatus(Map<Id, Opportunity> oldMap, List<Opportunity> newOpps) {
            List<Opportunity> filteredOpps = new List<Opportunity>();
            for (Opportunity newOpp: newOpps) {
                if (oldMap.get(newOpp.Id).StageName != newOpp.StageName) {
                    filteredOpps.add(newOpp);
                }
            }
            return filteredOpps;
        }
    }

}
/**
 * @date 21.03.2023
 */
public with sharing class OpportunitySelector {

    public static List<Opportunity> byIdsNewestRelatedStageTracking(List<Opportunity> opps) {
        return [
                SELECT
                        (SELECT Id FROM Strage_Trackings__r ORDER BY CreatedDate DESC LIMIT 1)
                FROM Opportunity WHERE Id IN :opps
        ];
    }
}
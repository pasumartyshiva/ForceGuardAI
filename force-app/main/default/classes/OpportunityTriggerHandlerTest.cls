/**
 * @date 22.03.2023
 * @see OpportunityTriggerHandler
 */
@IsTest
private class OpportunityTriggerHandlerTest {

    @TestSetup
    private static void setupTestData() {
        User user = TestUtils.prepareUsers(Constants.Profile.NAME_MARKETING, 1)[0];
        insert user;

        System.runAs(user) {
            prepareData();
        }
    }

    @IsTest
    static void shouldCreateNewAndUpdateLastStageTrackingWhenStageIsChanged() {
        //Given
        User user = TestUtils.getUser(
                Constants.Profile.NAME_MARKETING
        );
        List<Opportunity> opps = getOpps();

        //When
        System.runAs(user) {
            opps[0].StageName = Constants.Opportunity.STAGE_UNDERSTAND_THE_OPPORTUNITY;
            opps[1].StageName = Constants.Opportunity.STAGE_ESTABLISH_THE_SCA_RISK;
            opps[2].StageName = Constants.Opportunity.STAGE_PRESCRIBE_LIFEVEST;
            update opps;
        }

        //Then
        List<CT_StageTracking__c> actualStageTrackings = getActualStageTrackings();
        verifyStageTrackings(actualStageTrackings, opps);
    }

    private static void prepareData() {
        List<Opportunity> opps = TestUtils.prepareOpportunities(3);
        insert opps;
    }

    private static void verifyStageTrackings(List<CT_StageTracking__c> actualStageTrackings, List<Opportunity> opps) {
        Assert.areEqual(6, actualStageTrackings.size(), '6 CT_StageTracking__c records should have been created');

        Map<Id, CT_StageTracking__c> stageTrackingsByOppId = getStageTrackingsByOppId(actualStageTrackings);

        verifyStageTracking(
                stageTrackingsByOppId.get(opps[0].Id),
                Constants.Opportunity.STAGE_UNDERSTAND_THE_OPPORTUNITY
        );
        verifyStageTracking(
                stageTrackingsByOppId.get(opps[1].Id),
                Constants.Opportunity.STAGE_ESTABLISH_THE_SCA_RISK
        );
        verifyStageTracking(
                stageTrackingsByOppId.get(opps[2].Id),
                Constants.Opportunity.STAGE_PRESCRIBE_LIFEVEST
        );
    }

    private static Map<Id, CT_StageTracking__c> getStageTrackingsByOppId(List<CT_StageTracking__c> actualStageTrackings) {
        Map<Id, CT_StageTracking__c> stageTrackingsByOppId = new Map<Id, CT_StageTracking__c>();
        for (CT_StageTracking__c stageTracking : actualStageTrackings) {
            stageTrackingsByOppId.put(stageTracking.CT_Opportunity__c, stageTracking);
        }
        return stageTrackingsByOppId;
    }

    private static void verifyStageTracking(CT_StageTracking__c stageTracking, String expectedStage) {
        Assert.areEqual(
                expectedStage,
                stageTracking.CT_StageName__c,
                'Wrong stage has been saved in CT_StageName__c field of CT_StageTracking__c object'
        );
        Assert.isTrue(stageTracking.CT_StartDateTime__c != null, 'CT_StartDateTime__c should has been filled');
        Assert.isTrue(stageTracking.CT_EndDateTime__c == null, 'CT_EndDateTime__c should be empty');
    }

    private static void verifyStageTrackingsOnOpp(List<CT_StageTracking__c> actualStageTrackings) {
        Assert.areEqual(3, actualStageTrackings.size(), '3 CT_StageTracking__c records should have been created');
        Map<String, CT_StageTracking__c> stageTrackingByStage = getStageTrackingByStage(actualStageTrackings);

        CT_StageTracking__c zeroStageTracking = stageTrackingByStage.get(Constants.Opportunity.STAGE_EARN_THE_RIGHT);
        Assert.isTrue(zeroStageTracking.CT_StartDateTime__c != null, 'CT_StartDateTime__c should has been filled');
        Assert.isTrue(zeroStageTracking.CT_EndDateTime__c != null, 'CT_EndDateTime__c should has been filled');

        CT_StageTracking__c firstStageTracking = stageTrackingByStage.get(Constants.Opportunity.STAGE_UNDERSTAND_THE_OPPORTUNITY);
        Assert.isTrue(firstStageTracking.CT_StartDateTime__c != null, 'CT_StartDateTime__c should has been filled');
        Assert.isTrue(firstStageTracking.CT_EndDateTime__c != null, 'CT_EndDateTime__c should has been filled');

        CT_StageTracking__c secondStageTracking = stageTrackingByStage.get(Constants.Opportunity.STAGE_PRESCRIBE_LIFEVEST);
        Assert.isTrue(secondStageTracking.CT_StartDateTime__c != null, 'CT_StartDateTime__c should has been filled');
        Assert.isTrue(secondStageTracking.CT_EndDateTime__c == null, 'CT_EndDateTime__c should be empty');
    }

    private static Map<String, CT_StageTracking__c> getStageTrackingByStage(List<CT_StageTracking__c> actualStageTrackings) {
        Map<String, CT_StageTracking__c> stageTrackingByStage = new Map<String, CT_StageTracking__c>();
        for (CT_StageTracking__c stageTracking : actualStageTrackings) {
            stageTrackingByStage.put(stageTracking.CT_StageName__c, stageTracking);
        }
        return stageTrackingByStage;
    }

    private static List<Opportunity> getOpps() {
        return [SELECT Id FROM Opportunity];
    }

    private static List<CT_StageTracking__c> getActualStageTrackings() {
        return [
                SELECT CT_Opportunity__c,
                        CT_StageName__c,
                        CT_StartDateTime__c,
                        CT_EndDateTime__c
                FROM CT_StageTracking__c
        ];
    }

    private static List<CT_StageTracking__c> getActualStageTrackingsByOppId(Id oppId) {
        return [
                SELECT CT_StageName__c,
                        CT_StartDateTime__c,
                        CT_EndDateTime__c
                FROM CT_StageTracking__c
                WHERE CT_Opportunity__c = :oppId
        ];
    }
}
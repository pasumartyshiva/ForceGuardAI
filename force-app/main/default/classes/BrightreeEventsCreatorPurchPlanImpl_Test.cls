@IsTest
public class BrightreeEventsCreatorPurchPlanImpl_Test {
    
    @TestSetup
    static void makeData(){
        XTest_BrightreeEventsDataCreator.createTestData();   
    }

    @IsTest
    static void prepareEventsTest(){
        List<PurchaserPlan> purchaserPlans = [
            SELECT Name, LV_Brightree__c, CDX_Brightree__c, BT_LV_Payer_Id__c, Brightree_Payer_Id_CDx__c
            FROM PurchaserPlan
        ];
        Test.startTest();
        List<SalesforceUpdates__e> result = (new BrightreeEventsCreatorPurchPlanImpl('Insert')).prepareEvents(purchaserPlans);
        Test.stopTest();
        Assert.isNotNull(result.get(0).ChangedFields__c, 'ChangedFields__c should not be null');
        Assert.isNotNull(result.get(0).RecordId__c, 'RecordId__c should not be null');
        Assert.isNotNull(result.get(0).Event_Type__c, 'Event_Type__c should not be null');
        Assert.isNotNull(result.get(0).Object_Type__c, 'Object_Type__c should not be null');
        Assert.isNotNull(result.get(0).External_Ids__c, 'External_Ids__c should not be null');
    }
    
}
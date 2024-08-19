@IsTest
public class PurchaserPlannerTriggerHandler_Test {
    
    @TestSetup
    static void makeData(){
        XTest_BrightreeEventsDataCreator.createTestData();
    }

    @IsTest
    static void sendPayerInformationOnInsertTest(){
        List<PurchaserPlan> purchaserPlans = [SELECT Name, LV_Brightree__c, CDx_Brightree__c FROM PurchaserPlan];
        Test.startTest();
        try {
            PurchaserPlannerTriggerHandler.sendPayerInformationOnInsert(purchaserPlans);
        } catch (Exception e) {
            Assert.fail(e.getMessage());
        }
        Test.stopTest();
    }

    @IsTest
    static void sendPayerInformationOnUpdateTest(){
        PurchaserPlan plan = new PurchaserPlan(
            Name = 'test plan',
            LV_Brightree__c = false
        );
        insert plan;
        PurchaserPlan plan2 = plan;
        plan2.LV_Brightree__c = true;
        Test.startTest();
        try {
            PurchaserPlannerTriggerHandler.sendPayerInformationOnUpdate(new List<PurchaserPlan>{plan2}, new Map<Id, PurchaserPlan>{
                plan.Id => plan
            });
        } catch (Exception e) {
            Assert.fail(e.getMessage());
        }
        Test.stopTest();
    }

}
@IsTest
public class SendFirstFitToBrightree_Test {
    
    @TestSetup
    static void makeData(){
        XTest_BrightreeEventsDataCreator.createTestData();
    }

    @IsTest
    static void publishFirstFitTest(){
        Map<Id, WorkOrder> workerdesToIds = new Map<Id, WorkOrder> ([
            SELECT Id
            FROM WorkOrder
        ]);
        Test.startTest();
        SendFirstFitToBrightree.publishFirstFit(new List<Id>(workerdesToIds.keySet()));
        Test.stopTest();
    }
}
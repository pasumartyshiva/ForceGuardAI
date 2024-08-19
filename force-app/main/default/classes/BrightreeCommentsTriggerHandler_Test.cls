@IsTest
public class BrightreeCommentsTriggerHandler_Test {
    
    @TestSetup
    static void makeData(){
        XTest_BrightreeEventsDataCreator.createTestData();
    }

    @IsTest
    static void prepareEventsTest(){
        List<Brightree_Comments__c> btComments = [
            SELECT Brightree_Notes_Jn__c, CreatedById, Comments__c, Brightree_Notes_Jn__r.Task_Id__c 
            FROM Brightree_Comments__c
        ];
        Test.startTest();
        try {
            BrightreeCommentsTriggerHandler.publishBTComments(btComments);
        } catch (Exception e) {
            Assert.fail(e.getMessage());
        }
        Test.stopTest();
    }
    
}
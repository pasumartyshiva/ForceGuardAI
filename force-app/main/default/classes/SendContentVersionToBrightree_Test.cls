@IsTest
public class SendContentVersionToBrightree_Test {

    @TestSetup
    static void makeData(){
        XTest_BrightreeEventsDataCreator.createTestData();
    }

    @IsTest
    static void publishDocumentToBrightreeTest(){
        LisT<ContentVersion> contentVesions = [SELECT FirstPublishLocationId, Title, CreatedById FROM ContentVersion]; 
        Test.startTest();
        SendContentVersionToBrightree.publishDocumentToBrightree(contentVesions, null);
        Test.stopTest();
    }
}
@IsTest
public class BrightreeEventsCreatorCVImpl_Test {
    
    @TestSetup
    static void makeData(){
        XTest_BrightreeEventsDataCreator.createTestData();
    }

    @IsTest
    static void prepareEventsTest(){
        Case cas = [SELECT ID FROM Case LIMIT 1];
        Account acc = [SELECT ID FROM Account LIMIT 1];
        Test.startTest();
        XTest_BrightreeEventsDataCreator.createTestCaseDate(cas, acc);
        LisT<ContentVersion> contentVesions = [
            SELECT FirstPublishLocationId, Title, CreatedById, Document_Class__c, PathOnClient, FileExtension
            FROM ContentVersion
        ]; 
        List<SalesforceUpdates__e> events = (new BrightreeEventsCreatorCVImpl()).prepareEvents(contentVesions);
        Test.stopTest();
        Assert.isNotNull(events.get(0).ChangedFields__c, 'ChangedFields__c should not be null');
        Assert.isNotNull(events.get(0).RecordId__c, 'RecordId__c should not be null');
        Assert.isNotNull(events.get(0).Event_Type__c, 'Event_Type__c should not be null');
        Assert.isNotNull(events.get(0).Object_Type__c, 'Object_Type__c should not be null');
        Assert.isNotNull(events.get(0).RelatedRecordDetails__c, 'RelatedRecordDetails__c should not be null');
    }
    
}
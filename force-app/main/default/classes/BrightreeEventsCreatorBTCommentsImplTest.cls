@isTest
public class BrightreeEventsCreatorBTCommentsImplTest {
    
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
        List<SalesforceUpdates__e> events = (new BrightreeEventsCreatorBTCommentsImpl()).prepareEvents(btComments);
        Test.stopTest();
        Assert.areEqual(1, events.size(), 'There should be one event in the result');
        Brightree_Comments__c retrievedBtComment = btComments.get(0);
        Assert.isTrue(events.get(0).External_Ids__c?.contains('12345'), 'External_Ids__c doesn\'t match the expected value');
        Assert.areEqual('Brightree_Comments__c', events.get(0).Object_Type__c, 'Object_Type__c doesn\'t match the expected value');
        Assert.areEqual('LifeVest Brightree comment insert', events.get(0).Event_Type__c, 'Event_Type__c doesn\'t match the expected value');
        Assert.areEqual(retrievedBtComment.Id, events.get(0).RecordId__c, 'RecordId__c doesn\'t match the expected value');
        Assert.isTrue(events.get(0).ChangedFields__c.contains(retrievedBtComment.Comments__c), 'ChangedFields__c doesn\'t match the expected value');
        Assert.isTrue(events.get(0).BT_Notes__c.contains(retrievedBtComment.Brightree_Notes_Jn__r.Task_Id__c), 'BT_Notes__c doesn\'t match the expected value');
        Assert.isTrue(events.get(0).RelatedRecordDetails__c.contains(retrievedBtComment.Brightree_Notes_Jn__c), 'RelatedRecordDetails__c doesn\'t match the expected value');
        Assert.areEqual(retrievedBtComment.Comments__c, events.get(0).Brightree_Comments__c, 'Brightree_Comments__c doesn\'t match the expected value');
    }

}
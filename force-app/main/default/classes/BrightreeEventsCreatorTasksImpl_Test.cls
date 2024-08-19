@IsTest
public class BrightreeEventsCreatorTasksImpl_Test {
    
    @TestSetup
    static void makeData(){
        XTest_BrightreeEventsDataCreator.createTestData();   
    }

    @IsTest
    static void prepareEventsTest(){
        List<Task> tasks = [
            SELECT Brightree_Notes_Jn__c, WhatId, AccountId, Type, RecordTypeId, Activity_Owner__c, OwnerId, BrightreeNoteKey__c, WhoId,
                Status, Priority, State__c
            FROM Task
        ];
        Test.startTest();
        List<SalesforceUpdates__e> result = (new BrightreeEventsCreatorTasksImpl('Update')).prepareEvents(tasks);
        Test.stopTest();
        Assert.isNotNull(result.get(0).External_Ids__c, 'External_Ids__c should not be null');
        Assert.isNotNull(result.get(0).RecordId__c, 'RecordId__c should not be null');
        Assert.isNotNull(result.get(0).Event_Type__c, 'Event_Type__c should not be null');
        Assert.isNotNull(result.get(0).RecordTypeId__c, 'RecordTypeId__c should not be null');
        Assert.isNotNull(result.get(0).Object_Type__c, 'Object_Type__c should not be null');
        Assert.isNotNull(result.get(0).ChildRecords__c, 'ChildRecords__c should not be null');
        Assert.isNotNull(result.get(0).RelatedRecordDetails__c, 'RelatedRecordDetails__c should not be null');
    }
}
@IsTest
public class SendNotesToBrightree_Test {

    @TestSetup
    static void makeData(){
        XTest_BrightreeEventsDataCreator.createTestData();   
    }

    @isTest
    static void testApplyTaskTypeOverrides() {
        Task lvTask = new Task (Type = 'AP Medical Record Request');
        Task cdxTask = new Task (Type = 'Addl Docs - Intake');
        List<Task> tasks = new List<Task> {
            lvTask,
            cdxTask
        };
        Test.startTest();
        SendNotesToBrightree.applyTaskTypeOverrides(tasks);
        Test.stopTest();
    }
    
    @isTest
    static void testSendNotesToBrightree() {
        List<Task> tasks = [
            SELECT Brightree_Notes_Jn__c, WhatId, AccountId, Type, RecordTypeId, Activity_Owner__c, OwnerId, BrightreeNoteKey__c, WhoId,
                Status, Priority, State__c
            FROM Task
        ];
        Test.startTest();
        SendNotesToBrightree.sendNotesToBrightree(tasks, 'Insert');
        Test.stopTest();
    }
}
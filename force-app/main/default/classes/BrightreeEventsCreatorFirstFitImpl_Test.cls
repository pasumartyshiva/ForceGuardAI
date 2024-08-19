@IsTest
public class BrightreeEventsCreatorFirstFitImpl_Test {
    
    @TestSetup
    static void makeData(){
        XTest_BrightreeEventsDataCreator.createTestData();   
    }

    @IsTest
    static void prepareEventsTest(){
        List<WorkOrder> workOrders = [
            SELECT Missed_SLA_Reason__c, CaseId, AccountId, Fitting_Completed_Date_Time__c, Case.WIP_State__c, Account.ZNumber__c, 
                Account.BrightreePTKeyLV__c
            FROM WorkOrder
        ];
        Test.startTest();
        List<SalesforceUpdates__e> result = (new BrightreeEventsCreatorFirstFitImpl()).prepareEvents(workOrders);
        Test.stopTest();
        WorkOrder workOrder = workOrders.get(0);
        SalesforceUpdates__e event = result.get(0);
        Assert.isTrue(event.ChangedFields__c.contains(workOrder.Account.BrightreePTKeyLV__c),  'ChangedFields__c doesn\'t match the expected value: ' + event.ChangedFields__c);
        Assert.isTrue(event.RecordId__c == workOrder.Id , 'RecordId__c doesn\'t match the expected value: ' + event.RecordId__c);
        Assert.isTrue(event.Event_Type__c == 'First Fit' , 'Event_Type__c doesn\'t match the expected value: ' + event.Event_Type__c);
        Assert.isTrue(event.Object_Type__c == 'WorkOrder' , 'Object_Type__c doesn\'t match the expected value: ' + event.Object_Type__c);
        Assert.isTrue(event.RelatedRecordDetails__c == workOrder.CaseId , 'RelatedRecordDetails__c doesn\'t match the expected value: ' + event.RelatedRecordDetails__c);
        
    }
    
}
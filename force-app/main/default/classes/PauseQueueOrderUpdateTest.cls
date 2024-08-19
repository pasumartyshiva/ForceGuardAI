@isTest
public class PauseQueueOrderUpdateTest {

    @isTest
    static void testBatchableLogic() {

        // Create Case records
        Case case1 = new Case(
            RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Order').getRecordTypeId(),
            Service_Type__c = 'LifeVest',
            DateTime_entering_Pause_Queue__c = System.now()-7,
            Dispensing_Decision__c = 'Able to Dispense',
            Status = 'In Progress'
        );
        Case case2 = new Case(
            RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Order').getRecordTypeId(),
            Service_Type__c = 'LifeVest',
            DateTime_entering_Pause_Queue__c = System.now()-5,
            Dispensing_Decision__c = 'Able to Dispense',
            Status = 'In Progress'
        );
        insert new List<Case>{case1, case2};

        // Execute the batch job
        Test.startTest();
        PauseQueueOrderUpdate batch = new PauseQueueOrderUpdate();
        Database.executeBatch(batch, 200);
        Test.stopTest();
    }
    
    @isTest
    static void testSchedulableLogic() {
        Test.startTest();
        
        // Schedule the job
        String cronExp = '0 0 * * * ?'; // Every hour at minute 0
        PauseQueueOrderUpdate schedulableJob = new PauseQueueOrderUpdate();
        System.schedule('PauseQueueOrderUpdateTestJob', cronExp, schedulableJob);
        
        // Verify that the scheduled job was created
        CronTrigger[] jobs = [SELECT Id, CronJobDetail.Name, CronExpression, State FROM CronTrigger WHERE CronJobDetail.Name = 'PauseQueueOrderUpdateTestJob'];
        System.assertEquals(1, jobs.size(), 'The schedulable job should be scheduled.');
        
        Test.stopTest();
    }
}
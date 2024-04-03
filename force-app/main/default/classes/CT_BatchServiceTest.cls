@IsTest
private class CT_BatchServiceTest {

    @TestSetup
    private static void setupTestData(){
        CT_GroupingOrgSettings__c setting = new CT_GroupingOrgSettings__c();
        setting.BatchScopeSize__c = 14;
        setting.DeleteBatchScopeSize__c = 50;

        insert setting;
    }

    @IsTest
    private static void runBatchServiceScheduleWithName() {
        Database.Batchable<SObject> batchable = new CT_CalculateGroupMembersBatch('Select Id From Account', null);

        Test.startTest();
        CT_BatchService.scheduleBatch(batchable, 10, 'Test_bServiceJob');
        CT_BatchService bService = new CT_BatchService(batchable, 10, 'Test_bServiceJob');
        String jobId = System.schedule('Test_bServiceJob', CT_BatchService.getSchString(10), bService);

        Assert.areEqual(true, CT_BatchService.isScheduledJob([SELECT Id, State FROM CronTrigger WHERE Id = :jobId]));

        Boolean isRelatedJobInProcess = CT_BatchService.isRelatedJobInProcess('Test_bServiceJob');
        Assert.isTrue(isRelatedJobInProcess);

        CT_BatchService.abortDeletedJob([SELECT Id, State FROM CronTrigger WHERE Id = :jobId]);
        Assert.areEqual(false, CT_BatchService.isScheduledJob([SELECT Id, State FROM CronTrigger WHERE Id = :jobId]));

        isRelatedJobInProcess = CT_BatchService.isRelatedJobInProcess('Test_bServiceJob');
        Assert.isFalse(isRelatedJobInProcess);

        jobId = System.schedule('Test_bServiceJob', CT_BatchService.getSchString(10), bService);
        Test.stopTest();

        Assert.areEqual(true, CT_BatchService.isScheduledJob([SELECT Id, State FROM CronTrigger WHERE Id = :jobId]));
    }

    @IsTest
    private static void runBatchServiceScheduleWithoutName() {
        Database.Batchable<SObject> batchable = new CT_CalculateGroupMembersBatch('Select Id From Account', null);

        Test.startTest();
        CT_BatchService.scheduleBatch(batchable, 10);
        CT_BatchService bService = new CT_BatchService(batchable, 10, 'Test_bServiceJob');
        String jobId = System.schedule('Test_bServiceJob', CT_BatchService.getSchString(10), bService);

        Assert.areEqual(true, CT_BatchService.isScheduledJob([SELECT Id, State FROM CronTrigger WHERE Id = :jobId]));

        Boolean isRelatedJobInProcess = CT_BatchService.isRelatedJobInProcess('Test_bServiceJob');
        Assert.isTrue(isRelatedJobInProcess);

        CT_BatchService.abortDeletedJob([SELECT Id, State FROM CronTrigger WHERE Id = :jobId]);
        Assert.areEqual(false, CT_BatchService.isScheduledJob([SELECT Id, State FROM CronTrigger WHERE Id = :jobId]));

        isRelatedJobInProcess = CT_BatchService.isRelatedJobInProcess('Test_bServiceJob');
        Assert.isFalse(isRelatedJobInProcess);

        jobId = System.schedule('Test_bServiceJob', CT_BatchService.getSchString(10), bService);
        Test.stopTest();

        Assert.areEqual(true, CT_BatchService.isScheduledJob([SELECT Id, State FROM CronTrigger WHERE Id = :jobId]));
    }
}
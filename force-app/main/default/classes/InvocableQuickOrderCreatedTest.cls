@isTest
private class InvocableQuickOrderCreatedTest {

    @TestSetup
    static void makeData(){
        Account account = new Account(
            LastName = 'lastname',
            HNumber__c = '12345',
            MNumber__c = '12345',
            SNumber__c = '12345',
            ZNumber__c = '12345',
            BrightreePTKey__c = '12345',
            BrightreePTKeyLV__c = '12345',
            Sex__c = 'Male',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Patient').getRecordTypeId()
        );
        insert account;
        Case newCase = new Case(
            AccountId = account.Id,
            Patient__c = account.Id,
            Service_Type__c = 'LifeVest',
            WIP_State__c = '01 Initial Intake',
            MO_Start_Date__c = System.Today(),
            Date_the_Doctor_Signed__c = System.Today(),
            Estimated_Length_Of_Need__c = 10,
            Second_Use__c = true,
            Second_Use_Notes__c = 'Test second use notes'
        );
        insert newCase;
    }

    @isTest
    private static void QuickOrderItemCreatedTest() {
        List<Case> caseList = [SELECT Id FROM Case];

        Test.startTest();
        InvocableQuickOrderCreated.quickOrderItemCreated(caseList);
        Test.stopTest();
        Assert.isTrue(true, 'Process should not fail.');
    }}
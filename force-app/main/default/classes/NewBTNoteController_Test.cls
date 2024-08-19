@IsTest
public class NewBTNoteController_Test {
    
    @TestSetup
    static void makeData(){
        Account account = new Account(
            LastName = 'lastname',
            PersonMailingCity = 'New York',
            PersonMailingState = 'NY',
            HNumber__c = '12345',
            MNumber__c = '12345',
            SNumber__c = '12345',
            ZNumber__c = '12345',
            BrightreePTKey__c = '12345',
            BrightreePTKeyLV__c = '12345',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Patient').getRecordTypeId()
        );
        insert account;
        List<Case> newCases = new List<Case>();
        Case newCase = new Case(
            AccountId = account.Id,
            Service_Type__c = 'LifeVest',
            WIP_State__c = '01 Initial Intake'
        );
        newCases.add(newCase);
        Case newCase2 = new Case(
            AccountId = account.Id,
            Service_Type__c = 'MCT',
            WIP_State__c = 'Pending Baseline (HFMS)'
        );
        newCases.add(newCase2);
        insert newCases;
    }

    @IsTest
    static void getRecordTypeIdByCaseServiceTypeTest(){
        Case lifevest = [SELECT Id FROM Case WHERE Service_Type__c = 'LifeVest' LIMIT 1];
        Case cdx = [SELECT Id FROM Case WHERE Service_Type__c != 'LifeVest' LIMIT 1];
        Test.startTest();
        String lvCaseRecordType = NewBTNoteController.getRecordTypeIdByCaseServiceType(lifevest.Id);
        String cdxCaseRecordType = NewBTNoteController.getRecordTypeIdByCaseServiceType(cdx.Id);
        Test.stopTest();
        String lifevestExpectedValue = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Reimbursement_LV').getRecordTypeId();
        String cdxExpectedValue = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Reimbursement_Tasks').getRecordTypeId();
        Assert.areEqual(lifevestExpectedValue, lvCaseRecordType, 'lifevest record type id doens\'t match');
        Assert.areEqual(cdxExpectedValue, cdxExpectedValue, 'cdx record type id doens\'t match');
    }

    @IsTest
    static void getDefaultDateTest(){
        Case lifevest = [SELECT Id FROM Case WHERE Service_Type__c = 'LifeVest' LIMIT 1];
        Case cdx = [SELECT Id FROM Case WHERE Service_Type__c != 'LifeVest' LIMIT 1];
        Test.startTest();
        Date lvDefaultDate = NewBTNoteController.getDefaultDate('Auth Discrepancy', lifevest.Id);
        Date cdxDefaultDate = NewBTNoteController.getDefaultDate('HFMS – Reauth to Appeals', cdx.Id);
        Date notExisting = NewBTNoteController.getDefaultDate('This is not an existing task type', cdx.Id);
        Test.stopTest();
        Assert.areEqual(System.today().addDays(1) , lvDefaultDate, 'LifeVest task date doen\'t match the expected value');
        Assert.areEqual(System.today().addDays(0) , cdxDefaultDate, 'CDx task date doen\'t match the expected value');
        Assert.isNull(notExisting, 'This default date should be null');
    }

    @IsTest
    static void getCaseInfoTest(){
        Case existingCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Case foundCase = NewBTNoteController.getCaseInfo(existingCase.Id);
        Test.stopTest();
        Assert.isNotNull(foundCase.Account.PersonContactId, 'Account.PersonContactId should not be null.');
        Assert.isNotNull(foundCase.Service_Type__c, 'Service_Type__c should not be null.');
    }

    @IsTest
    static void upsertTaskTest(){
        Task task = new Task(
            BrightreeNoteKey__c = '12345'
        );
        Test.startTest();
        Task createdTask = NewBTNoteController.upsertTask(task);
        Test.stopTest();
        Assert.isNotNull(createdTask.Id, 'New task should have an Id');
    }

}
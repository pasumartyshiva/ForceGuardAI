@isTest
public class XTest_BrightreeEventsDataCreator {
    public static void createTestData() {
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
            Service_Type__c = 'LifeVest',
            WIP_State__c = '01 Initial Intake',
            MO_Start_Date__c = System.Today(),
            Date_the_Doctor_Signed__c = System.Today(),
            Estimated_Length_Of_Need__c = 10,
            Second_Use__c = true
        );
        insert newCase;
        Task task = new Task(
            WhatId = newCase.Id,
            BrightreeNoteKey__c = '12345',
            WhoId = [SELECT Id FROM Contact WHERE AccountId = :account.Id].Id
        );
        insert task;
        Brightree_Notes_Jn__c btNote = new Brightree_Notes_Jn__c(
            Task_Id__c = task.Id
        );
        insert btNote;
        task.Brightree_Notes_Jn__c = btNote.Id;
        update task;
        Brightree_Comments__c btComment = new Brightree_Comments__c(
            Brightree_Notes_Jn__c = btNote.Id,
            Comments__c = 'test comments'
        );
        insert btComment;
    }

    public static void createTestCaseDate(Case newCase, Account account) {
        WorkOrder workOrder = new WorkOrder(
            Missed_SLA_Reason__c = 'Awaiting D/C',
            CaseId = newCase.Id,
            AccountId = account.Id,
            Fitting_Completed_Date_Time__c = System.today()
        );
        insert workOrder;
        PurchaserPlan plan = new PurchaserPlan(
            Name = 'test plan',
            LV_Brightree__c = true
        );
        insert plan;
        MemberPlan memberPlan = new MemberPlan(
            Name = 'test member plan',
            MemberId = account.Id,
            PlanId = plan.Id,
            PrimarySecondaryTertiary = 'Primary',
            Subscriber_First_Name__c = 'test name',
            Subscriber_Last_Name__c = 'test lastname'
        );
        insert memberPlan;
        CarePreauth carePreauth = new CarePreauth(
            Authorization_Reference_Number__c = '12345',
            Order__c = newCase.Id,
            MemberPlanId = memberPlan.Id
        );
        insert carePreauth;   
        ContentVersion contentVersion = new ContentVersion(
            FirstPublishLocationId = newCase.Id,
            Title = 'This is a test document',
            ContentUrl = 'https://test.test'
        );
        insert contentVersion;
    }
}
@isTest
public with sharing class PhysicianSearch_Test {

    @TestSetup
    public static void createTestData() {
        Account account = new Account(
            LastName = 'lastname',
            HNumber__c = '12345',
            MNumber__c = '12345',
            SNumber__c = '12345',
            ZNumber__c = '12345',
            BrightreePTKey__c = '12345',
            BrightreePTKeyLV__c = '12345',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Patient').getRecordTypeId()
        );
        insert account;
        Case newCase = new Case(
            AccountId = account.Id,
            Service_Type__c = 'LifeVest',
            WIP_State__c = '01 Initial Intake'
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
            PrimarySecondaryTertiary = 'Primary'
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

    @isTest
    static void testLinkFacility() {
        Test.startTest();
            Account acc = new Account(
                LastName = 'PatientName',
                RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Patient'),
                ZNumber__c = 'ZNUM1234',
                PersonBirthdate = Date.today(),
                PersonMailingCity = 'New York',
                PersonMailingState = 'NY',
                BrightreePTKey__c = '1234'
            );
            Account facility = new Account(
                Name = 'Parent',
                RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Facility')
            );
            insert new List<Account>{acc, facility};

            Contact con = new Contact(
                AccountId = facility.Id,
                FirstName = 'Physician',
                LastName = 'Physician'
            );
            insert con;

            insert new MemberPlan(
                PrimarySecondaryTertiary = 'Primary',
                Coverage_Sheet_Type__c = 'Medicare',
                Status = 'Active',
                MemberId = acc.Id
            );

            Case cas = new Case(
                AccountId = acc.Id,
                RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Case', 'Order'),
                Service_Type__c = 'HST',
                Status = 'Device Delivery',
                SpecificReasonforDenial__c = 'Same/similar;No coverage',
                WorkstationOrderID__c = '12345',
                WorkstationPatientID__c = '67890',
                MO_Start_Date__c = Date.today(),
                Estimated_Length_Of_Need__c = 10,
                Estimated_Length_Of_Need_Units__c = 'Days',
                Prescribing_Physician__c = con.Id
            );
            insert cas;

            PhysicianSearch.linkPhysician(con.Id, cas.Id);
            
            List<PhysicianApiCalloutService.ApiPhysician> physiciansParsed 
                = (List<PhysicianApiCalloutService.ApiPhysician>) JSON.deserialize(PhysicianApiCalloutService_Mock.stdResponse(), List<PhysicianApiCalloutService.ApiPhysician>.class);
            PhysicianSearch.createAndLinkPhysician(physiciansParsed.get(0), cas.Id);


            List<PhysicianSearch.FlowInput> flowInputList = new List<PhysicianSearch.FlowInput>();

            PhysicianSearch.FlowInput flowInput = new PhysicianSearch.FlowInput();
                flowInput.caseId = cas.Id;
                flowInput.physicianDataStr = JSON.serialize(physiciansParsed.get(1));
                flowInputList.add(flowInput);
            List<PhysicianSearch.FlowOutput> flowOutputList = PhysicianSearch.createAndLinkPhysicianString(flowInputList);
        Test.stopTest();

        // Case updatedCase = [SELECT Id, Facility__c FROM Case WHERE Id = :cas.Id];
        // System.assertEquals(facility.Id, updatedCase.Facility__c, 'Case should be linked to the facility');

        // List<HealthcarePractitionerFacility> relations = [SELECT Id FROM HealthcarePractitionerFacility];
        // System.assertEquals(1, relations.size(), 'One relationship should be created');
    }
}
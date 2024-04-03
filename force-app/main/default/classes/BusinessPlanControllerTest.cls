@IsTest
public class BusinessPlanControllerTest {
    @TestSetup
    static void makeData(){

        Account hospital = new Account();
        hospital.Name = 'Test Hospital';
        hospital.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Facility').getRecordTypeId();
        insert hospital;
        
        List<Contact> contacts = TestUtils.prepareContacts(hospital.Id, 10);
        insert contacts;

        Business_Plan__c plan = new Business_Plan__c();
        plan.Facility__c = hospital.Id; 
        plan.Name = 'Test Plan for Facility';
        plan.Overall_goal_for_the_plan__c = 'We plan to achieve adequate code coverage';
        insert plan; 


        String body = 'A business plan.';
        ContentNote noteRecord = new ContentNote();
        noteRecord.Title = body;
        noteRecord.Content = Blob.valueOf(body.escapeHTML4());
        insert noteRecord;

        ContentDocumentLink link = new ContentDocumentLink();
        link.LinkedEntityId = plan.Id; 
        link.ContentDocumentId = noteRecord.Id;
        link.Visibility = 'AllUsers'; 
        insert link;

        Sales_Strategy__c strategy = new Sales_Strategy__c();
        strategy.Facility__c = hospital.Id;
        strategy.Business_Plan__c = plan.Id;
        strategy.Action_Plan__c = 'Planned Actions';
        insert strategy; 
 
        Measurable_Outcome__c outcome = new Measurable_Outcome__c();
        outcome.Sales_Strategy__c = strategy.Id; 
        insert outcome; 
        
        Personal_Development__c pd = new Personal_Development__c();
        pd.Business_Plan__c = plan.Id; 
        insert pd; 

        Target_and_Tactic__c tt = new Target_and_Tactic__c();
        tt.Sales_Strategy__c = strategy.Id; 
        tt.Facility__c = hospital.Id;
        tt.Business_Plan__c = plan.Id; 
        tt.Type__c = 'Target';
        insert tt; 

        Task tacticTask = new Task();
        tacticTask.ActivityDate = Date.today();
        tacticTask.Subject='Sample Task';
        tacticTask.WhatId = tt.Id;
        tacticTask.Target_and_Tactic__c = tt.Id; 
        tacticTask.OwnerId = UserInfo.getUserId();
        tacticTask.Status='In Progress';
        tacticTask.WhoId = contacts[0].Id;
        insert tacticTask; 
    }
 
    @IsTest
    public static void businessPlanControllerTest() {
        Business_Plan__c plan = [SELECT Id, 
            Name, 
            Overall_goal_for_the_plan__c 
        FROM Business_Plan__c LIMIT 1];

        PageReference pageRef = Page.BusinessPlan;
        Test.setCurrentPage(pageRef);     
                
        Test.startTest();
        ApexPages.standardController controller = new ApexPages.standardController(plan);
        BusinessPlanController page = new BusinessPlanController(controller);
        Test.stopTest();

        System.assertEquals(plan.Id, page.businessPlanRecord.Id);
        System.assertEquals(plan.Name, page.businessPlanWrapper.CurrentBusinessPlan.BusinessPlanName);
        System.assertEquals(plan.Overall_goal_for_the_plan__c, page.businessPlanWrapper.CurrentBusinessPlan.OverallGoalForPlan);
        System.assertEquals(1, page.businessPlanWrapper.BusinessPlanTactics.size());
        System.assertEquals(1, page.businessPlanWrapper.BusinessPlanSalesStrategy.size());
        System.assertEquals(1, page.businessPlanWrapper.BusinessPlanTargets.size());
        System.assertEquals(1, page.businessPlanWrapper.BusinessPlanMeasurableOutcomes.size());
        System.assertEquals(1, page.businessPlanWrapper.BusinessPlanPersonalDevelopment.size());
        
    }
}
@isTest
public with sharing class DepartmentTriggerHandlerTest {
    
    @TestSetup
    static void makeData(){

        Id hospitalRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Hospital').getRecordTypeId();

        Account hospital = new Account();
        hospital.Name = 'Test Hospital';
        hospital.RecordTypeId = hospitalRecordTypeId;
        insert hospital;

        Department__c department = new Department__c();
        department.Account__c = hospital.Id;
        department.Department__c = 'Cardiac MRI';
        insert department;
    }

    @IsTest
    static void beforeInsertTestSuccess(){
        
        Id hospitalId = [SELECT Id FROM Account WHERE Name = 'Test Hospital' LIMIT 1].Id;
        Department__c department = new Department__c();
        department.Account__c = hospitalId;
        department.Department__c = 'Cardiac Rehab';

        Test.startTest();
        insert department;
        Test.stopTest();

        Department__c createdDepartment = [SELECT Id, Department__c FROM Department__c WHERE Id = :department.Id];        
        System.assertEquals('Cardiac Rehab', createdDepartment.Department__c, 'The name should match the created Department Name for this test.');
    }

    @IsTest
    static void beforeInsertTestFail(){
        
        Id hospitalId = [SELECT Id FROM Account WHERE Name = 'Test Hospital' LIMIT 1].Id;
        Department__c department = new Department__c();
        department.Account__c = hospitalId;
        department.Department__c = 'Cardiac MRI';

        Test.startTest();
        Exception exc;
        try {
            insert department;
        }
        catch (Exception e) {
            exc = e;
        }
        Test.stopTest();

        System.assertEquals(true, exc.getMessage().contains('This account already has a Cardiac MRI Department'), 'The department should not have been created and an error should have been thrown.');
    }
}
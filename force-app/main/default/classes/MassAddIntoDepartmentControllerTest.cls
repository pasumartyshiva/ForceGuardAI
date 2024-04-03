@isTest
public with sharing class MassAddIntoDepartmentControllerTest {

    @testSetup
    static public void makeData() {

        Id providerRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Provider').getRecordTypeId();
        Id hospitalRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Hospital').getRecordTypeId();

        Account hospital = new Account();
        hospital.Name = 'Test Hospital';
        hospital.RecordTypeId = hospitalRecordTypeId;
        insert hospital;

        List<Contact> providers = new List<Contact>();
        Contact provider1 = new Contact();
        provider1.FirstName = 'Chris';
        provider1.LastName = 'Test 1';
        provider1.MobilePhone = '(222) 111-1122';
        provider1.Phone = '(222) 111-1122';
        provider1.AccountId = hospital.Id;
        provider1.RecordTypeId = providerRecordTypeId;
        providers.add(provider1);

        Contact provider2 = new Contact();
        provider2.FirstName = 'Chris';
        provider2.LastName = 'Test 2';
        provider2.MobilePhone = '(222) 111-1122';
        provider2.Phone = '(222) 111-1122';
        provider2.AccountId = hospital.Id;
        provider2.RecordTypeId = providerRecordTypeId;
        providers.add(provider2);

        Contact provider3 = new Contact();
        provider3.FirstName = 'Chris';
        provider3.LastName = 'Test 3';
        provider3.MobilePhone = '(222) 111-1122';
        provider3.Phone = '(222) 111-1122';
        provider3.AccountId = hospital.Id;
        provider3.RecordTypeId = providerRecordTypeId;
        providers.add(provider3);

        // Insert all test Contacts
        insert providers;

        Department__c department = new Department__c();
        department.Account__c = hospital.Id;
        department.Department_Text__c = 'Test Department';
        insert department;

        Department_Member__c departmentMember1 = new Department_Member__c();
        departmentMember1.Contact__c = provider1.Id;
        departmentMember1.Department__c = department.Id;
        insert departmentMember1;

        Department_Member__c departmentMember2 = new Department_Member__c();
        departmentMember2.Contact__c = provider2.Id;
        departmentMember2.Department__c = department.Id;
        insert departmentMember2;

    }

    @isTest
    static public void testSearchRecordsContacts() {

        Id accountId = [SELECT Id FROM Account WHERE Name = 'Test Hospital' LIMIT 1].Id;
        Test.startTest();
        List<Contact> contacts = MassAddIntoDepartmentController.searchRecords('Test', accountId);
        Test.stopTest();

        System.assertEquals(3, contacts.size(), 'You should have 3 Contacts for this test.');
    }

    @isTest
    static public void testSearchRecordsContactsNoResults() {

        Id accountId = [SELECT Id FROM Account WHERE Name = 'Test Hospital' LIMIT 1].Id;
        Test.startTest();
        List<Contact> noContacts = MassAddIntoDepartmentController.searchRecords('Random', accountId);
        Test.stopTest();
        System.assertEquals(0, noContacts.size(), 'You should have 0 Contact for this test.');
    }

    @isTest
    static public void testAddRecordsToDepartment() {

        List<Contact> records = [SELECT Id, Name FROM Contact WHERE Name LIKE '%TEST%'];
        String jsonRecords = JSON.serialize(records);

        Department__c department = [SELECT Id FROM Department__c WHERE Department_Text__c = 'Test Department' LIMIT 1];
        Test.startTest();
        Integer nbMembersInserted = MassAddIntoDepartmentController.addRecordsToDepartment(jsonRecords, department.Id);
        Test.stopTest();

        System.assertEquals(1, nbMembersInserted, 'You should have only 1 new Department Members for this test. 2 are already inserted in the Test Setup.');
    }

    @isTest
    static public void testAddRecordsToDepartmentNoInsert() {

        List<Account> records = [SELECT Id, Name FROM Account WHERE Name LIKE '%NO ACCOUNTS%'];
        String jsonRecords = JSON.serialize(records);

        Department__c department = [SELECT Id FROM Department__c WHERE Department_Text__c = 'Test Department' LIMIT 1];
        Test.startTest();
        Integer nbMembersInserted = MassAddIntoDepartmentController.addRecordsToDepartment(jsonRecords, department.Id);
        Test.stopTest();

        System.assertEquals(0, nbMembersInserted, 'You should have 0 new Department Members for this test. 3 are already inserted in the Test Setup.');
    }
}
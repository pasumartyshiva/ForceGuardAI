@IsTest
public with sharing class DuplicateDetectionHelperTest {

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
    }



    @isTest
    static public void testWrapContactsNoContacts() {
        Test.startTest();
        List<DuplicateDetectionHelper.DuplicateContact> wrappedContacts = DuplicateDetectionHelper.getDuplicateContactsWithNames(new List<Id>());
        Test.stopTest();

        System.assertEquals(0, wrappedContacts.size());
    }

    @isTest
    static public void testWrapContactsWithContacts() {
        Map<Id,Contact> contactMap = new Map<Id,Contact>([SELECT Id FROM Contact]);

        Test.startTest();
        List<DuplicateDetectionHelper.DuplicateContact> wrappedContacts = DuplicateDetectionHelper.getDuplicateContactsWithNames(new List<Id>(contactMap.keySet()));
        Test.stopTest();

        System.assertEquals(contactMap.size(), wrappedContacts.size());
        for(DuplicateDetectionHelper.DuplicateContact wrappedContact : wrappedContacts){
            String recordId = wrappedContact.relativeURL.replaceAll('/','');
            System.assert(contactMap.keySet().contains(recordId));
        }
    }
}
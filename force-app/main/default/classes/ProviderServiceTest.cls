@isTest
private class ProviderServiceTest {

    @isTest
    static void testProviderService() {
        
         // Create a test Account related to the provider
        Account testAccount = new Account(
            Name = 'Test Account',
            BillingStreet = '123 Test Street',
            Phone = '123-456-7890',
            Fax = '987-654-3210'
        );
        insert testAccount;
        // Create a test contact with the Provider record type
        Contact testProvider = new Contact(
            FirstName = 'Test',
            LastName = 'Provider',
            NPI__c = '123456789',
            AccountId = testAccount.id,
            RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Provider').getRecordTypeId()
        );
        insert testProvider;

        // Create a test case related to the provider
        Case testCase = new Case(
            Subject = 'Test Case',
            ContactId = testProvider.Id,
            Service_Type__c = 'LifeVest'
        );
        insert testCase;

        // Create a test facility related to the provider
        Account testFacility = new Account(
            Name = 'Test Facility',
            BillingStreet = '123 Test Street',
            Phone = '123-456-7890',
            Fax = '987-654-3210'
        );
        insert testFacility;

        HealthcarePractitionerFacility testPractitionerFacility = new HealthcarePractitionerFacility(
            PractitionerId = testProvider.Id,
            Name = 'Test',
            AccountId = testFacility.Id
        );
        insert testPractitionerFacility;

        // Make a mock HTTP request to the REST service
        Test.startTest();
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.requestURI = '/services/apexrest/providerService';
        request.addParameter('firstName', 'Test');
        request.addParameter('lastName', 'Provider');
        request.addParameter('npi', '123456789');
        RestContext.request = request;
        RestContext.response = response;

        // Call the REST service
        ProviderService.doGet();

        // Verify the response
        String responseBody = response.responseBody.toString();
        System.assertEquals(true, responseBody.contains('Provider'));
        System.assertEquals(true, responseBody.contains('Test Facility'));
        
        Test.stopTest();
    }
}
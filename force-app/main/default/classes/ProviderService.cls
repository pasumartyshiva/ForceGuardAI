@RestResource(urlMapping='/providerService/*')
global with sharing class ProviderService {

    @HttpGet
    global static String doGet() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        String firstName = req.params.get('firstName');
        String lastName = req.params.get('lastName');
        String npi = req.params.get('npi');
        system.debug('==firstName=='+firstName);
        system.debug('==lastName=='+lastName);
        system.debug('==npi=='+npi);
		Id contactRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Provider').getRecordTypeId();
        // Query Provider information
        // Dynamic query string
        String queryString = 'SELECT Id, FirstName, LastName, NPI__c, AccountId FROM Contact WHERE RecordTypeId = :contactRecordTypeId';

        // Add conditions based on provided parameters
        if (firstName != null && lastName != null) {
            queryString += ' AND FirstName = :firstName AND LastName = :lastName';
        } else if (npi != null) {
            queryString += ' AND NPI__c = :npi';
        }

        // Query Provider information
        List<Contact> providers = Database.query(queryString);

        // Collect provider Ids for case query
        Set<Id> providerIds = new Set<Id>();
        for (Contact provider : providers) {
            providerIds.add(provider.Id);
        }
		system.debug('==providerIds=='+providerIds);
        // Query Cases related to Providers
        Map<Id, Integer> providerCasesCountMap = new Map<Id, Integer>();
        List<Case> cases = [SELECT ContactId FROM Case WHERE ContactId IN :providerIds];
        for (Case c : cases) {
            if (providerCasesCountMap.containsKey(c.ContactId)) {
                providerCasesCountMap.put(c.ContactId, providerCasesCountMap.get(c.ContactId) + 1);
            } else {
                providerCasesCountMap.put(c.ContactId, 1);
            }
        }
		system.debug('==cases=='+cases);
        system.debug('==providerCasesCountMap=='+providerCasesCountMap);
        // Initialize the response object list
        List<Map<String, Object>> responseList = new List<Map<String, Object>>();
		// Query Facilities related to Providers through HealthCloudPractitionerFacility
        Map<Id, List<HealthcarePractitionerFacility>> providerFacilitiesMap = new Map<Id, List<HealthcarePractitionerFacility>>();
       
        for (HealthcarePractitionerFacility practitionerFacility : [SELECT PractitionerId, Account.Name, Account.BillingAddress, Account.Phone, Account.Fax, AccountId
                                                                        FROM HealthcarePractitionerFacility
                                                                        WHERE PractitionerId IN :providerIds]) {
            if (!providerFacilitiesMap.containsKey(practitionerFacility.PractitionerId)) {
                providerFacilitiesMap.put(practitionerFacility.PractitionerId, new List<HealthcarePractitionerFacility>());
            }
                providerFacilitiesMap.get(practitionerFacility.PractitionerId).add(practitionerFacility);
            
        }
         system.debug('==providerFacilitiesMap=='+providerFacilitiesMap);
        for (Contact provider : providers) {
            // Initialize the response map for the current provider
            Map<String, Object> responseMap = new Map<String, Object>();
			system.debug('==providerFacilitiesMap.get(provider.Id)=='+providerFacilitiesMap.get(provider.Id));
            responseMap.put('firstName', provider.FirstName);
            responseMap.put('lastName', provider.LastName);
            responseMap.put('npi', provider.NPI__c);
            responseMap.put('sfProviderRecordId', provider.Id);

            // Check if the provider has no related cases
            responseMap.put('isNewProvider', !providerCasesCountMap.containsKey(provider.Id) || providerCasesCountMap.get(provider.Id) == 0);

            // Query Facilities related to the Provider through HealthcarePractitionerFacility
            List<HealthcarePractitionerFacility> practitionerFacilities = new List<HealthcarePractitionerFacility>();
            if(providerFacilitiesMap.get(provider.Id) !=null){
                practitionerFacilities = providerFacilitiesMap.get(provider.Id);
            }else{
                responseMap.put('facilities', 'No facilities asssociated with this provider');
                responseList.add(responseMap);
            }
            // Initialize list for facilities in the response
            List<Map<String, Object>> facilitiesList = new List<Map<String, Object>>();

            // Populate facility information in the response
            if(!practitionerFacilities.isempty()){
                for (HealthcarePractitionerFacility  practitionerFacility : practitionerFacilities) {
                Map<String, Object> facilityMap = new Map<String, Object>();
                facilityMap.put('facilityName', practitionerFacility.Account.Name);
                facilityMap.put('address', practitionerFacility.Account.BillingAddress);
                facilityMap.put('phone', practitionerFacility.Account.Phone);
                facilityMap.put('fax', practitionerFacility.Account.Fax);
                facilityMap.put('sfFacilityRecordId', practitionerFacility.AccountId);
                
                facilitiesList.add(facilityMap);
            }

            responseMap.put('facilities', facilitiesList);

            // Add the response map to the list
            responseList.add(responseMap);
            }
            
        }

        // Convert response list to JSON
        String responseBody = JSON.serialize(responseList);

        res.addHeader('Content-Type', 'application/json');
        res.responseBody = Blob.valueOf(responseBody);

        return res.responseBody.toString();
    }
}
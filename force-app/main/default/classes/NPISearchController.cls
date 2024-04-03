public with sharing class NPISearchController {

	private static Id providerRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Provider').getRecordTypeId();

	/**
	* @description Retrieves the list of States from the global Territory picklist
	* @author cdellac@penrodsoftware.com | 09-03-2021 
	* @return Map<String, String> 
	**/
	@AuraEnabled(cacheable=true)
	public static Map<String, String> retrieveStates() {

		Map<String,String> mapLabelVal = new Map<String,String>();
		Map<String, Schema.SObjectField> fieldMap = Contact.getSObjectType().getDescribe().fields.getMap();
		List<Schema.PicklistEntry> values = fieldMap.get('MailingStateCode').getDescribe().getPickListValues();
		for (Schema.PicklistEntry a : values) {
		   mapLabelVal.put(a.getValue(), a.getLabel());
		}
		return mapLabelVal;
	}

	@AuraEnabled(Cacheable=true)
	public static String getDefaultUrl() {
		return Url.getSalesforceBaseUrl().toExternalForm();
	}

	@AuraEnabled
	public static List<Contact> getProvidersFromSf(Map<String, String> params) {
		List<Contact> existingProviders = new List<Contact>();
		String npi = params.get('number');
		String firstName = params.get('first_name');
		String lastName = params.get('last_name');
		String name = params.get('first_name') + ' ' + params.get('last_name');
		String city = params.get('city');
		String state = params.get('state');

		if (npi != null && npi != '') {
			existingProviders = [SELECT FirstName, LastName, Phone, NPI__c, MailingStreet, MailingCity,
			MailingState, MailingPostalCode, MailingCountry, RecordTypeId, Id FROM Contact WHERE NPI__c = :npi AND RecordTypeId = :providerRecordTypeId];
		}
		else {
			existingProviders = [SELECT FirstName, LastName, Phone, NPI__c, MailingStreet, MailingCity,
			MailingState, MailingPostalCode, MailingCountry, RecordTypeId, Id FROM Contact WHERE RecordTypeId = :providerRecordTypeId AND (FirstName LIKE :firstName OR LastName LIKE :lastName)];
		}
		System.debug(existingProviders);
		return existingProviders;
	}
	
	public static List<NPIResponse> makeNpiAPIRequest(Map<String, String> params, String npiType) {
		List<NPIResponse> searchResults = new List<NPIResponse>();

		String url = 'https://npiregistry.cms.hhs.gov/api/?enumeration_type=NPI-' + npiType + '&limit=200&address_purpose=&version=2.1';

		system.debug('>>> url');
		system.debug(url);

		for(String key : params.keySet()) {
			if(params.get(key) != null && params.get(key) != '') {
				// Account for cities with multiple words
				if(key == 'city') {
					url += '&' + key + '=' + params.get(key).trim().replace(' ', '%20');
				} else {
					url += '&' + key + '=' + params.get(key);
				}
			}		
		}
			

		HttpRequest req = new HttpRequest();
		req.setEndpoint(url);
		req.setMethod('GET');

		HttpResponse res;
		Http h = new Http();
		try {
			res = h.send(req);
		}catch(System.CalloutException e) {
			throw new AuraHandledException('We were not able to process your search. Please try again.');
		}
			
		String body = res.getBody();
		system.debug('body ==> '+body);
		if(!String.isBlank(body)) {
			system.debug('body not blank ==> '+body);
			body = body.replace('"number"', '"num"');
			body = body.replace('"desc"', '"description"');
			NPIResponse searchResult = (NPIResponse)JSON.deserialize(body, NPIResponse.class);
			if(searchResult.result_count != '0') searchResults.add(searchResult);
		}
		return searchResults;
	}

	@AuraEnabled
	public static List<Provider> getProvidersFromNPI(Map<String, String> params) {

		List<Provider> providers = new List<Provider>();
		
		List<NPIResponse> responses = makeNpiAPIRequest(params, '1');
		for(NPIResponse response : responses){
			system.debug('>>> response');
			system.debug(response);
			if(response != null && response.results != null) {
				Map<String, Provider> npi_list = new Map<String, Provider>();
				
				for(Result result : response.results) {
					// Filter out for only specific credential codes
					if(result.enumeration_type=='NPI-1') {
		
							Provider provider = new Provider();
							provider.firstName = result.basic.first_name != null ? result.basic.first_name.toLowerCase().capitalize() : '';
							provider.middleName = result.basic.middle_name != null ? result.basic.middle_name.toLowerCase().capitalize() : '';
							provider.lastName = result.basic.last_name != null ? result.basic.last_name.toLowerCase().capitalize() : '';
							provider.credential = result.basic.credential;
							provider.npi = result.num;
							
							for(Address addr : result.addresses) {
								if(addr.address_purpose == 'LOCATION') {
									provider.phone = addr.telephone_number;
									provider.otherPhone = addr.fax_number;
									provider.locationCity = addr.city.toLowerCase().capitalize();
									provider.locationCountry = addr.country_name;
									provider.locationPostal = addr.postal_code;
									provider.locationState = addr.state;
									provider.locationStreet = '';
									String[] street = addr.address_1.split(' ');
									for(String word : street) {
										provider.locationStreet += word.toLowerCase().capitalize() + ' ';
									}
								}
								else if(addr.address_purpose == 'MAILING') {
									provider.phone = addr.telephone_number;
									provider.otherPhone = addr.fax_number;
									provider.mailingCity = addr.city.toLowerCase().capitalize();
									provider.mailingCountry = addr.country_name;
									provider.mailingPostal = addr.postal_code;
									provider.mailingState = addr.state;
									provider.mailingStreet = '';
									String[] street = addr.address_1.split(' ');
									for(String word : street) {
										provider.mailingStreet += word.toLowerCase().capitalize() + ' ';
									}
								}
							}
							System.debug(provider);
							providers.add(provider);
							npi_list.put(provider.npi, provider);
					}
				}

            // -- Need to check if any of these providers already exists.

            List<Contact> existingProviders = [SELECT FirstName, LastName, Phone, NPI__c, MailingStreet, MailingCity,
			                                          MailingState, MailingPostalCode, MailingCountry, RecordTypeId, Id 
                                               FROM Contact 
                                               WHERE NPI__c in :npi_list.keySet() AND RecordTypeId = :providerRecordTypeId];
            
            for( Contact ep : existingProviders ) {
                // Find the object for the NPI and set the Salesforce ID.
                Provider fp = npi_list.get(ep.NPI__c);
                fp.sfId = ep.Id;
            }
		}
		else if(response == null || response.results == null) {
			//return null;
		}
	}

	return providers;

}

	@AuraEnabled
	public static Contact saveProvider(String firstName, String middleName, String lastName, 
			String npi, String credential, String locationStreet,
			String locationCity, String locationState, String locationCountry,
			String locationPostal, String phone, String otherPhone, String mailingStreet,
			String mailingCity, String mailingState, String mailingCountry,
			String mailingPostal) 
	{
		Id contactProviderRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Provider').getRecordTypeId();
		Id accountProviderRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Facility').getRecordTypeId();

		Account account = [SELECT Id FROM Account WHERE RecordTypeId = :accountProviderRecordTypeId LIMIT 1];

		Contact provider = new Contact(
			FirstName = firstName,
			LastName = lastName,
			Phone = phone,
			Fax = otherPhone,
			Title = credential,
			NPI__c = npi,
			MailingStreet = mailingStreet,
			MailingCity = mailingCity,
			MailingState = mailingState,
			MailingPostalCode = mailingPostal,
			MailingCountry = mailingCountry,
			RecordTypeId = contactProviderRecordTypeId,
			AccountId = account.Id
		);
		upsert provider;
		return provider;
	}
    
	@TestVisible 
	public class Provider {
        @AuraEnabled public String sfId { get; set; } 
		@AuraEnabled public String firstName { get; set; }
		@AuraEnabled public String middleName { get; set; }
		@AuraEnabled public String lastName { get; set; }
		@AuraEnabled public String credential { get; set; }
		@AuraEnabled public String npi { get; set; }
		@AuraEnabled public String specialty { get; set; }
		@AuraEnabled public String locationCity { get; set; }
		@AuraEnabled public String locationStreet { get; set; }
		@AuraEnabled public String locationCountry { get; set; }
		@AuraEnabled public String locationPostal { get; set; }
		@AuraEnabled public String locationState { get; set; }
		@AuraEnabled public String mailingCity { get; set; }
		@AuraEnabled public String mailingStreet { get; set; }
		@AuraEnabled public String mailingCountry { get; set; }
		@AuraEnabled public String mailingPostal { get; set; }
		@AuraEnabled public String mailingState { get; set; }
		@AuraEnabled public String phone { get; set; }
		@AuraEnabled public String otherPhone { get; set; }
	}

	// TODO Add Phys, asst, therapist

	private class NPIResponse {
		String result_count;
		List<Result> results;
	}

	private class Result {
		List<Address> addresses;
		Basic basic;
		String created_epoch;
		String enumeration_type;
		List<Identifier> identifiers;
		String last_updated_epoch;
		String num;
		List<OtherName> other_names;
		List<Taxonomy> taxonomies;
	}

	private class Address {
		String address_1;
		String address_2;
		String address_purpose;
		String address_type;
		String city;
		String country_code;
		String country_name;
		String fax_number;
		String postal_code;
		String state;
		String telephone_number;

	}

	private class Basic {
		String credential;
		String enumeration_date;
        String name;
		String first_name;
		String middle_name;
		String gender;
		String last_name;
		String last_updated;
		String name_prefix;
		String sole_proprietor;
		String status;
	}

	private class Identifier {
		String code;
		String description;
		String identifier;
		String issuer;
		String state;
	}

	private class OtherName {
		String last_name;
		String credential;
		String first_name;
        String organization_name;
		String code;
		String t;

	}

	private class Taxonomy {
		String code;
		String description;
		String license;
		Boolean primary;
		String state;
	}
}
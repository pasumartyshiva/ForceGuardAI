public with sharing class BusinessAccountFormApexController {
    private static Id officeLocationRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Facility').getRecordTypeId();
    private static Id providerRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Provider').getRecordTypeId();

    @AuraEnabled
    public static Account getCurrentAccount(Id recordId){
        Account acct = [SELECT Id,
                               Name,
                               BillingStreet, 
                               BillingCity,  
                               BillingState, 
                               BillingPostalCode, 
                               BillingCountry
                        FROM Account 
                        WHERE Id =: recordId];
        return acct;
    }

    @AuraEnabled
    public static List<Account> searchForBusinessAccounts(String name, Map<String, Object> address){
        system.debug('searchForBusinessAccounts');
        List<Account> listOfBusinessAccounts = new List<Account>();
        List<String> filters = new List<String>();
        Address addr = (Address)JSON.deserialize(JSON.serialize(address), Address.class);
        system.debug('address');
        system.debug(addr);
        Boolean isAddressNull = true;
        String acctName;
        String city;
        String street;
        string state;
        string postalCode;
        String country;

        String query = 'SELECT Name, Phone, Facility_NPI__c, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode, ShippingCountry,' +
                        ' BillingStreet, BillingCity,  BillingState, BillingPostalCode, BillingCountry, RecordTypeId, RecordType.Name, Id FROM Account ';

        if (!String.isBlank(name)) {
            acctName = '%' + String.escapeSingleQuotes(name) + '%';
            filters.add('Name LIKE :acctName ');
        }
    
        if (!String.isBlank(addr.Street)) {
            street = '%' + String.escapeSingleQuotes(addr.Street) + '%';
            filters.add('(BillingStreet LIKE :street)');
        }

        if (!String.isBlank(addr.City)) {
            city = '%' + String.escapeSingleQuotes(addr.City) + '%';
            filters.add('(BillingCity LIKE :city)');
        }

        if (!String.isBlank(addr.State)) {
            state = '%' + String.escapeSingleQuotes(addr.State) + '%';
            filters.add('(BillingState LIKE :state)');
        }

        if (!String.isBlank(addr.PostalCode)) {
            postalCode = '%' + String.escapeSingleQuotes(addr.PostalCode) + '%';
            filters.add('(BillingPostalCode LIKE :postalCode)');
        }

        if (!String.isBlank(addr.Country)) {
            country = '%' + String.escapeSingleQuotes(addr.Country) + '%';
            filters.add('(BillingCountry LIKE :country)');
        }

        
        if (filters.size() > 0) {
            query += 'WHERE (' + String.join(filters, ' AND ') +') ';
        } 
               
        
        System.debug('>>> query: ' + query);

        listOfBusinessAccounts = Database.query(query);
                                        
        for (Account a : listOfBusinessAccounts) {
            system.debug(a);
        }
        
        system.debug('>>> Accounts to return');
        system.debug(listOfBusinessAccounts);
        return listOfBusinessAccounts;
    }

    @AuraEnabled
	public static String saveProvider(String firstName, String middleName, String lastName, 
			String npi, String credential, String locationStreet,
			String locationCity, String locationState, String locationCountry,
			String locationPostal, String phone, String otherPhone, String mailingStreet,
			String mailingCity, String mailingState, String mailingCountry,
			String mailingPostal, String accountId, String providerType, String selectedRecordType) {
        system.debug('>>> accountId: ' + accountId); 
        String error = ''; 
		Contact provider = new Contact(
			FirstName = firstName,
			LastName = lastName,
            Phone = phone,
            Fax = otherPhone,
			Title = credential,
			NPI__c = npi,
			MailingStreet = mailingStreet,
			MailingCity = mailingCity,
			// MailingState = mailingState,
            MailingStateCode = mailingState,
			MailingPostalCode = mailingPostal,
			MailingCountry = mailingCountry,
			RecordTypeId = selectedRecordType,
            AccountId = accountId
		);

        Database.UpsertResult sr = Database.upsert(provider, false);
        System.debug(sr);
        if (sr.isSuccess()) {
            return JSON.serialize(provider);
        } else {
            for (Database.Error err : sr.getErrors()){

                if (err instanceof Database.DuplicateError) {
                    Datacloud.DuplicateResult duplicateResult = ((Database.DuplicateError)err).getDuplicateResult();
                    error += duplicateResult.getErrorMessage();
                }else{
                    error += err.getMessage() + ' ';
                }
            }
            throw new AuraHandledException(error);
        }
        
	}

    @AuraEnabled
	public static String saveAccount(String name, String street, String city, String state, String postalCode, String country, String locationType) {
        String error;

		Account facilityAccount = new Account(
			Name = name,
			BillingStreet = street,
            BillingCity = city,
            BillingState = state,
            BillingPostalCode = postalCode,
            BillingCountry = country,
			RecordTypeId = officeLocationRecordTypeId
		);

        System.debug(facilityAccount);

        Database.SaveResult sr = Database.insert(facilityAccount, false);

        if (sr.isSuccess()) {
            return facilityAccount.Id;
        } else {
            for (Database.Error err : sr.getErrors()){
                error = err.getMessage();
            }
            throw new AuraHandledException(error);
        }
        
	}
}
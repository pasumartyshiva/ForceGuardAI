@isTest
private class NPISearchControllerTest {
	private static Id physicianRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Provider').getRecordTypeId();

	public static String CON_FNAME = 'Stacy';
	public static String CON_LNAME = 'Doe';
	public static String NPI = '1283747839';

	public static String CON2_FNAME = 'John';
	public static String CON2_LNAME = 'Doe';
	public static String NPI2 = '4583747619';

	public static String TYPE = 'physician';
    public static String COMPANY_NAME = 'Walgreens';
	public static String FIRST_NAME = 'Mary';
	public static String MID_NAME = 'C';
	public static String LAST_NAME = 'Burke';
	public static String NPI3 = '150882501';
	public static String NPI4 = '15088250';
	public static String MAIL_STREET = '11211 W Lincoln Ave';
	public static String MAIL_CITY = 'Milwaukee';
    public static String MAIL_STATE_CODE = 'WI';
    public static String MAIL_STATE = 'Wisconsin';
    public static String MAIL_POSTAL = '532271035';
    public static String MAIL_COUNTRY_CODE = 'US';
    public static String MAIL_COUNTRY = 'United States';
	public static String PHONE = '414-955-5900';
	public static String SPECIALTY = 'Obstetrics & Gynecology';
	public static String CREDENTIAL = 'M.D.';

	@testSetup
    static void testSetup() {
		Id providerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Facility').getRecordTypeId();
    	Id providerContactRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Provider').getRecordTypeId();
		Account acc = new Account(Name = 'Provider Facility', RecordTypeId = providerAccountRecordTypeId);
		insert acc;
    	Contact con = new Contact(FirstName=CON_FNAME, AccountId = acc.Id, LastName=CON_LNAME, NPI__c=NPI, RecordTypeId=providerContactRecordTypeId);
    	Contact con2 = new Contact(FirstName=CON2_FNAME, AccountId = acc.Id,LastName=CON2_LNAME, NPI__c=NPI2, RecordTypeId=providerContactRecordTypeId);
		Contact con3 = new Contact(FirstName=FIRST_NAME, AccountId = acc.Id, LastName=LAST_NAME, NPI__c=NPI4, RecordTypeId=providerContactRecordTypeId);
    	insert new List<Contact>{con, con2, con3}; 
    }
	
	@isTest 
	static void testGetProvidersFromNPI() {
		StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
		mock.setStaticResource('npi_result');
		mock.setStatusCode(200);
		mock.setStatus('OK');
		mock.setHeader('Content-Type', 'application/json');
		Test.setMock(HttpCalloutMock.class, mock);
		Map<String, String> params = new Map<String, String>();
		params.put('type', 'all');
		params.put('first_name', 'Mary');
		params.put('city', 'Milwaukee');
		params.put('state', 'WI');
        List<NPISearchController.Provider> providers = new List<NPISearchController.Provider>();
		Test.startTest();
        	 providers = NPISearchController.getProvidersFromNPI(params);
        Test.stopTest();
		System.debug(providers.size());
        System.assert(providers.size() > 0);
        System.assertEquals('Mary', providers[0].firstName);
        System.assertEquals('Bernacchi', providers[0].lastName);
	}


	@isTest 
	static void testGetProvidersFromSF() {
		Map<String, String> params = new Map<String, String>();
		params.put('first_name', 'Stacy');
		params.put('last_name', 'Doe');

		List<Contact> con = NPISearchController.getProvidersFromSf(params);
		System.assertEquals(NPI, con[0].NPI__c);

		params.put('number', NPI2);
		params.remove('first_name');
		params.remove('last_name');
		con = NPISearchController.getProvidersFromSf(params);
		System.debug(con);
		System.assertEquals(CON2_FNAME, con[0].FirstName);	
	}

	@isTest
	static void testSaveProvider() {
		Contact provider = NPISearchController.saveProvider(FIRST_NAME+CON_FNAME, MID_NAME, LAST_NAME, 
			NPI3, CREDENTIAL, null, null, null, null, null, PHONE, null, 
			MAIL_STREET, MAIL_CITY, MAIL_STATE_CODE, MAIL_COUNTRY, MAIL_POSTAL);

		Contact a = [SELECT FirstName, LastName, Phone, NPI__c, MailingStreet, MailingCity,
			MailingState, MailingPostalCode, MailingCountry, RecordTypeId, Id FROM Contact WHERE NPI__c=:NPI3 LIMIT 1];

		System.assertEquals(a.Id, provider.Id);

	}	
}
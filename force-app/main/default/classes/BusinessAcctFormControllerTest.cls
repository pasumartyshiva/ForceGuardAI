@isTest
public class BusinessAcctFormControllerTest {
    private static Id facilityRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Facility').getRecordTypeId();
    private static Id physicianRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Provider').getRecordTypeId();

    public static String COMPANY_NAME = 'Walgreens';
    public static String FIRST_NAME = 'Mary';
    public static String MID_NAME = 'C';
    public static String LAST_NAME = 'Burke';
    public static String NPI3 = '150884825';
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
    public static String LOCATION_TYPE = 'Office Location';

    @TestSetup
    static void makeData(){
        Account a1 = new Account();
        a1.Name = 'Doctor 1';
        a1.BillingStreet = '219 N Milwaukee St';
        a1.BillingPostalCode = '53202';
        a1.BillingCity = MAIL_CITY;
        a1.BillingStateCode = MAIL_STATE_CODE;
        a1.BillingCountryCode = MAIL_COUNTRY_CODE;
        a1.RecordTypeId = facilityRecordTypeId;

        Account a2 = new Account();
        a2.Name = 'Nurse 1';
        a2.BillingStreet = '1619 N Farwell Ave';
        a2.BillingPostalCode = '53202';
        a2.BillingCity = MAIL_CITY;
        a2.BillingStateCode = MAIL_STATE_CODE;
        a2.BillingCountryCode = MAIL_COUNTRY_CODE;
        a2.RecordTypeId = facilityRecordTypeId;

        insert new List<Account>{a1, a2};

    }

    @isTest
    public static void testSearchBusinessAccounts() {
        Map<String, Object> addr = new Map<String, Object>();
        addr.put('street', '219 N Milwaukee St');
        addr.put('city', 'Milwaukee');
        addr.put('postalCode', '53202');
        addr.put('state', 'WI');
        addr.put('country', 'United States');

        Map<String, Object> addr2 = new Map<String, Object>();


        Test.startTest();
        List<Account> accountsNoNameNoAddress =  BusinessAccountFormApexController.searchForBusinessAccounts('', addr2);
        List<Account> accountsByNameNoAddress =  BusinessAccountFormApexController.searchForBusinessAccounts('Nurse', addr2);
        List<Account> accountsByNameWithAddress = BusinessAccountFormApexController.searchForBusinessAccounts('Doctor', addr);
        Test.stopTest();

        System.assertEquals(2, accountsNoNameNoAddress.size());
        System.assertEquals(1, accountsByNameNoAddress.size());
        System.assertEquals(1, accountsByNameWithAddress.size());
    }

    @isTest
    public static void testSearchBusinessAccountsNo() {
        Map<String, Object> addr = new Map<String, Object>();
        addr.put('street', '219 N Milwaukee St');
        addr.put('city', 'Milwaukee');
        addr.put('postalCode', '53202');
        addr.put('state', 'WI');
        addr.put('country', 'United States');

        Map<String, Object> addr2 = new Map<String, Object>();


        Test.startTest();
        List<Account> accountsByNameNoAddress =  BusinessAccountFormApexController.searchForBusinessAccounts('Nurse', addr2);
        List<Account> accountsByNameWithAddress = BusinessAccountFormApexController.searchForBusinessAccounts('Doctor', addr);
        Test.stopTest();

        System.assertEquals(1, accountsByNameNoAddress.size());
        System.assertEquals(1, accountsByNameWithAddress.size());
    }

   	@isTest
	static void testSaveProvider() {
        Id aId = [SELECT Id FROM Account LIMIT 1].Id;

        Test.startTest();
		String provider = BusinessAccountFormApexController.saveProvider(FIRST_NAME, MID_NAME, LAST_NAME, 
        NPI3, CREDENTIAL, null, null, null, null, null, PHONE, null, 
        MAIL_STREET, MAIL_CITY, MAIL_STATE_CODE,  MAIL_COUNTRY,  MAIL_POSTAL,String.valueOf(aId), 'Type',String.valueOf(physicianRecordTypeId));
        Test.stopTest();

		Contact c = [SELECT FirstName, LastName, Phone, NPI__c, MailingStreet, MailingCity,
			MailingState, MailingPostalCode, MailingCountry, RecordTypeId, Id, AccountId FROM Contact WHERE NPI__c = :NPI3];

        Contact p = (Contact)JSON.deserialize(provider, Contact.class);
		System.assertEquals(c.FirstName, p.FirstName);
        System.assertEquals(c.AccountId, p.AccountId);
	}

    @isTest
	static void testSaveAccount() {
        Test.startTest();
        String account = BusinessAccountFormApexController.saveAccount('Test Account',
            MAIL_STREET, MAIL_CITY, MAIL_STATE_CODE,  MAIL_POSTAL, MAIL_COUNTRY,  LOCATION_TYPE);
        Test.stopTest();

        System.assertEquals('001', account.substring(0,3));
	}


//     @isTest
// 	static void testSaveDuplicateAccountError() {
//         Boolean duplicateExceptionCaught = false; 

//         Test.startTest();
//         String account = BusinessAccountFormApexController.saveAccount('Test Account',
//             MAIL_STREET, MAIL_CITY, MAIL_STATE_CODE,  MAIL_POSTAL, MAIL_COUNTRY,  LOCATION_TYPE);

//         try{
//             BusinessAccountFormApexController.saveAccount('Test Account',
//         MAIL_STREET, MAIL_CITY, MAIL_STATE_CODE,  MAIL_POSTAL, MAIL_COUNTRY,  LOCATION_TYPE);
//         }catch(Exception e){
//             duplicateExceptionCaught = true; 
//         }
//         Test.stopTest();

//         System.assert(duplicateExceptionCaught);
// 	}
}
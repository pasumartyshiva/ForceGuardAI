@IsTest
public class VerifyPECOSCtrlTest {
    
    @istest
    public static void caseTestMethod(){
        id facilityRT = [Select id from recordtype where sobjecttype = 'Account' and developername = 'Facility'].id;
        Account at = new Account(Name = 'UTC',phone = '876784343',recordtypeid=facilityRT,CT_AccountStatus__c='Active',Facility_NPI__c='1562299999',BillingStreet='Pittsburg',BillingCity='Texas',BillingPostalCode='94111',BillingState='CA',Firm_Type__c='Hospital');
        insert at;
        
        Contact ct = new Contact();
        ct.LastName='test';
        ct.FirstName='user'; 
        ct.Email='sample@abc.com';
        ct.NPI__c='1639523194';
        ct.AccountId=at.Id;
        ct.MailingStreet = '123 Main St';
        ct.MailingCity = 'Anytown';
        ct.MailingState = 'CA';
        ct.MailingPostalCode = '123456';
        ct.MailingCountry = 'United States';
        insert ct;
        
        /* Case cs= new Case();
cs.Able_to_Dispense_Allowed__c=true;
cs.Prescribing_Physician__c=ct.Id;
insert cs;*/
        
        test.startTest();
        String actual=VerifyPECOSCtrl.fetchAPIData(ct.Id);
        test.stopTest();
        
    }
    @istest
    public static void caseTestMethod1(){
        
        id patientRT = [Select id from recordtype where sobjecttype = 'Account' and developername = 'Patient'].id;
        Account oldAccount = new Account(FirstName = 'Old Account',LastName='Test',phone = '876784343',recordtypeid=patientRT);
        insert oldAccount;
        oldAccount.PersonMailingStreet = '123 Main St';
        oldAccount.PersonMailingCity = 'Anytown';
        oldAccount.PersonMailingState = 'CA';
        oldAccount.PersonMailingPostalCode = '12345';
        oldAccount.PersonMailingCountry = 'United States';
        update oldAccount;
        
        MemberPlan mpRec=new MemberPlan(PrimarySecondaryTertiary = 'Primary',Coverage_Sheet_Type__c='Medicare',Status='Active',MemberId=oldAccount.Id);
        insert mpRec;
        
        id facilityRT = [Select id from recordtype where sobjecttype = 'Account' and developername = 'Facility'].id;
        Account at = new Account(Name = 'UTC',phone = '876784343',recordtypeid=facilityRT,CT_AccountStatus__c='Active',BrightreePTKey__c='678665678',Facility_NPI__c='1562299999',BillingStreet='Pittsburg',BillingCity='Texas',BillingPostalCode='94111',BillingState='CA',Firm_Type__c='Hospital');
        insert at;
        
        Contact ct = new Contact();
        ct.LastName='test';
        ct.FirstName='user';
        ct.Email='sample@abc.com';
        ct.NPI__c='1639523194';
        ct.AccountId=at.Id;
        ct.MailingStreet = '123 Main St';
        ct.MailingCity = 'Anytown';
        ct.MailingState = 'CA';
        ct.MailingPostalCode = '123456';
        ct.MailingCountry = 'United States';
        insert ct;
        
        Case cs= new Case();
        cs.Able_to_Dispense_Allowed__c=true;
        cs.Prescribing_Physician__c=ct.Id;
        cs.PECOS_PACID__c='12345678';
        cs.AccountId=oldAccount.Id;
        cs.Send_to_Billing__c=false;
        insert cs;  
        
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new pecoCalloutMock());
        String res=VerifyPECOSCtrl.fetchAPIData(cs.Id);       
        test.stopTest();
           
    }
    /* @istest
    public static void caseTestMethod2(){
        
        id patientRT = [Select id from recordtype where sobjecttype = 'Account' and developername = 'Patient'].id;
        Account oldAccount = new Account(FirstName = 'Old Account',LastName='Test',phone = '876784343',recordtypeid=patientRT);
        insert oldAccount;
        oldAccount.PersonMailingStreet = '123 Main St';
        oldAccount.PersonMailingCity = 'Anytown';
        oldAccount.PersonMailingState = 'CA';
        oldAccount.PersonMailingPostalCode = '12345';
        oldAccount.PersonMailingCountry = 'United States';
        update oldAccount;
        
        MemberPlan mpRec=new MemberPlan(PrimarySecondaryTertiary = 'Primary',Coverage_Sheet_Type__c='Medicare',Status='Active',MemberId=oldAccount.Id);
        insert mpRec;
        
        id facilityRT = [Select id from recordtype where sobjecttype = 'Account' and developername = 'Facility'].id;
        Account at = new Account(Name = 'UTC',phone = '876784343',recordtypeid=facilityRT,CT_AccountStatus__c='Active',BrightreePTKey__c='678665678');
        insert at;
        
        Contact ct = new Contact();
        ct.LastName='test';
        ct.FirstName='user';
        ct.Email='sample@abc.com';
        ct.NPI__c='1639523194';
        ct.AccountId=at.Id;
        ct.MailingStreet = '123 Main St';
        ct.MailingCity = 'Anytown';
        ct.MailingState = 'CA';
        ct.MailingPostalCode = '123456';
        ct.MailingCountry = 'United States';
        insert ct;
        
        Case cs= new Case();
        cs.Able_to_Dispense_Allowed__c=true;
        cs.Prescribing_Physician__c=ct.Id;
        cs.PECOS_PACID__c='12345678';
        cs.AccountId=oldAccount.Id;
        cs.Send_to_Billing__c=false;
        insert cs;  
        
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new ExampleCalloutMockNull());
        String res=VerifyPECOSCtrl.fetchAPIData(cs.Id);       
        test.stopTest();
        
        
    }*/
}
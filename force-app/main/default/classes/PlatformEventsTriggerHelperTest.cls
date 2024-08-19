@isTest
private class PlatformEventsTriggerHelperTest {
    
    @isTest
    static void  testCaptureAndPublishChanges() {
        // Test data setup
        id patientRT = [Select id from recordtype where sobjecttype = 'Account' and developername = 'Patient'].id;
        Account oldAccount = new Account(FirstName = 'Old Account',LastName='Test',phone = '876784343',recordtypeid=patientRT);
        insert oldAccount;
        
        oldAccount.phone = '3423334343';
        oldAccount.BrightreePTKey__c = '334242';
        update oldAccount;
        
        // Call the method
        Test.startTest();
        platformEventsTriggerHelper.captureAndPublishChanges('Account', new List<sObject>{oldAccount}, new Map<Id, sObject>{oldAccount.Id => oldAccount});
        Test.stopTest();
        
        
    }
    
    @isTest
    static void testCaptureAndPublishEOUChanges() {
        // Test data setup
        id patientRT = [Select id from recordtype where sobjecttype = 'Account' and developername = 'Patient'].id;
        Account oldAccount = new Account(FirstName = 'Old Account',LastName='Test',BrightreePTKey__c = '876784343',recordtypeid=patientRT);
        insert oldAccount;
        
        // Assign the Address to the Contact's Mailing Address field
        oldAccount.PersonMailingStreet = '123 Main St';
        oldAccount.PersonMailingCity = 'Anytown';
        oldAccount.PersonMailingState = 'CA';
        oldAccount.PersonMailingPostalCode = '12345';
        oldAccount.PersonMailingCountry = 'United States';
        update oldAccount;
        MemberPlan mpRec=new MemberPlan(PrimarySecondaryTertiary = 'Primary',Coverage_Sheet_Type__c='Medicare',Status='Active',MemberId=oldAccount.Id);
        insert mpRec;
        Case oldCase = new Case(Subject = 'Old Account',Patient__c = oldAccount.id,AccountId=oldAccount.id);
        insert oldCase;
        oldCase.End_Of_Use_Category__c='Cancellation/Refusal';//Prefit EOU';
        oldCase.WorkstationPatientID__c = '3423334343';
        oldCase.WorkstationOrderID__c = '334242';
        oldCase.End_of_Use_Date__c = system.today()-5;
        oldCase.Specific_End_Of_Use_Reason__c = 'SNF';
        update oldCase;
        
        // Call the method
        Test.startTest();
        platformEventsTriggerHelper.captureEOUChanges('Case', new List<sObject>{oldCase}, new Map<Id, sObject>{oldCase.Id => oldCase});
        Test.stopTest();
        
        
    }
    
    @isTest
    static void testCaptureAndPublishEOUChanges1() {
        // Test data setup
        
        id patientRT = [Select id from recordtype where sobjecttype = 'Account' and developername = 'Patient'].id;
        Id FacActID= [Select id from recordtype where sobjecttype = 'Account' and developername ='Facility'].Id;
        Account oldAccount = new Account(FirstName = 'Old Account',LastName='Test',BrightreePTKey__c = '876784343',recordtypeid=patientRT);
        insert oldAccount;
        Account newAccount = new Account(Name = 'New Account');
        insert newAccount;
        
        // Assign the Address to the Contact's Mailing Address field
        oldAccount.PersonMailingStreet = '123 Main St';
        oldAccount.PersonMailingCity = 'Anytown';
        oldAccount.PersonMailingState = 'CA';
        oldAccount.PersonMailingPostalCode = '12345';
        oldAccount.PersonMailingCountry = 'United States';
        update oldAccount;
        MemberPlan mpRec=new MemberPlan(PrimarySecondaryTertiary = 'Primary',Coverage_Sheet_Type__c='Medicare',Status='Active',MemberId=oldAccount.Id);
        insert mpRec;
        ContactPointAddress cpRec= new ContactPointAddress();
        cpRec.IsDefault=true;
        cpRec.AddressType='Billing';
        cpRec.ParentId=oldAccount.Id;
        cpRec.UsageType='Home';
        cpRec.Permanent_Temporary__c='Permanent';
        cpRec.Street = '123 Main';
        cpRec.City = 'Anytown';
        cpRec.Country='United States';
        cpRec.State='CA';
        cpRec.PostalCode='12345';
        insert cpRec;
        /*ContactPointAddress cpRec1= new ContactPointAddress();
cpRec1.IsDefault=true;
cpRec1.AddressType='Shipping';
cpRec1.ParentId=oldAccount.Id;
cpRec1.UsageType='Home';
cpRec1.Permanent_Temporary__c='Permanent';
cpRec1.Street = '123 Main';
cpRec1.City = 'Anytown';
cpRec1.Country='United States';
cpRec1.State='CA';
cpRec1.PostalCode='12345';
insert cpRec1;*/
        
        Case oldCase = new Case(Subject = 'Old Account',Patient__c = oldAccount.id,AccountId=oldAccount.id);
        insert oldCase;
        HealthCondition HcRec= new HealthCondition(Order__c=oldCase.Id,PatientId=oldAccount.Id,DiagnosticStatus='Active',Diagnosis_Sequence__c=123456);
        insert HcRec;
        Contact ctRec= new Contact(FirstName='tester',LastName='Sample',Email='test001@zoll.com',NPI__c='12345678',AccountId=newAccount.Id);
        insert ctRec;
        ctRec.MailingStreet = '123 Main St';
        ctRec.MailingCity = 'Anytown';
        ctRec.MailingState = 'CA';
        ctRec.MailingPostalCode = '123456';
        ctRec.MailingCountry = 'United States';
        update ctRec;        
        oldCase.Service_Type__c='HST';
        oldCase.End_Of_Use_Category__c='Cancellation/Refusal';
        oldCase.WorkstationPatientID__c = '3423334343';
        oldCase.WorkstationOrderID__c = '334242';
        oldCase.End_of_Use_Date__c = system.today()-5;
        oldCase.Specific_End_Of_Use_Reason__c = 'SNF';
        oldCase.Send_to_Billing__c=true;
        oldCase.Prescribing_Physician__c=ctRec.Id;
        update oldCase;
        CarePreauth cpaRec=new CarePreauth(Order__c=oldCase.Id,MemberPlanId=mpRec.Id);
        insert cpaRec;
        List<Case> csList=new List<Case>();
        csList.add(oldCase);
        
        // Call the method
        Test.startTest();
        platformEventsTriggerHelper.captureEOUChanges('Case', new List<sObject>{oldCase}, new Map<Id, sObject>{oldCase.Id => oldCase});
        platformEventsTriggerHelper.captureAndPublishChangeswithChildren('Case', new List<sObject>{oldCase}, new Map<Id, sObject>{oldCase.Id => oldCase});
        platformEventsTriggerHelper.captureAndPublishChangeswithChildren('Account', new List<sObject>{oldAccount}, new Map<Id, sObject>{oldAccount.Id => oldAccount});
        // getServiceResourceChildRecords
        Test.stopTest();       
    }
     @isTest
    static void testCaptureAndPublishEOUChanges12() {
        // Test data setup
        
        id patientRT = [Select id from recordtype where sobjecttype = 'Account' and developername = 'Patient'].id;
        Id FacActID= [Select id from recordtype where sobjecttype = 'Account' and developername ='Facility'].Id;
        Account oldAccount = new Account(FirstName = 'Old Account',LastName='Test',BrightreePTKey__c = '876784343',recordtypeid=patientRT);
        insert oldAccount;
        Account newAccount = new Account(Name = 'New Account');
        insert newAccount;
        
        // Assign the Address to the Contact's Mailing Address field
        oldAccount.PersonMailingStreet = '123 Main St';
        oldAccount.PersonMailingCity = 'Anytown';
        oldAccount.PersonMailingState = 'CA';
        oldAccount.PersonMailingPostalCode = '12345';
        oldAccount.PersonMailingCountry = 'United States';
        update oldAccount;
        MemberPlan mpRec=new MemberPlan(PrimarySecondaryTertiary = 'Primary',Coverage_Sheet_Type__c='Medicare',Status='Active',MemberId=oldAccount.Id);
        insert mpRec;
        ContactPointAddress cpRec= new ContactPointAddress();
        cpRec.IsDefault=true;
        cpRec.AddressType='Shipping';
        cpRec.ParentId=oldAccount.Id;
        cpRec.UsageType='Home';
        cpRec.Permanent_Temporary__c='Permanent';
        cpRec.Street = '123 Main';
        cpRec.City = 'Anytown';
        cpRec.Country='United States';
        cpRec.State='CA';
        cpRec.PostalCode='12345';
        insert cpRec;
        /*ContactPointAddress cpRec1= new ContactPointAddress();
cpRec1.IsDefault=true;
cpRec1.AddressType='Shipping';
cpRec1.ParentId=oldAccount.Id;
cpRec1.UsageType='Home';
cpRec1.Permanent_Temporary__c='Permanent';
cpRec1.Street = '123 Main';
cpRec1.City = 'Anytown';
cpRec1.Country='United States';
cpRec1.State='CA';
cpRec1.PostalCode='12345';
insert cpRec1;*/
        
        Case oldCase = new Case(Subject = 'Old Account',Patient__c = oldAccount.id,AccountId=oldAccount.id);
        insert oldCase;
        HealthCondition HcRec= new HealthCondition(Order__c=oldCase.Id,PatientId=oldAccount.Id,DiagnosticStatus='Active',Diagnosis_Sequence__c=123456);
        insert HcRec;
        Contact ctRec= new Contact(FirstName='tester',LastName='Sample',Email='test001@zoll.com',NPI__c='12345678',AccountId=newAccount.Id);
        insert ctRec;
        ctRec.MailingStreet = '123 Main St';
        ctRec.MailingCity = 'Anytown';
        ctRec.MailingState = 'CA';
        ctRec.MailingPostalCode = '123456';
        ctRec.MailingCountry = 'United States';
        update ctRec;        
        oldCase.Service_Type__c='HST';
        oldCase.End_Of_Use_Category__c='Cancellation/Refusal';
        oldCase.WorkstationPatientID__c = '3423334343';
        oldCase.WorkstationOrderID__c = '334242';
        oldCase.End_of_Use_Date__c = system.today()-5;
        oldCase.Specific_End_Of_Use_Reason__c = 'SNF';
        oldCase.Send_to_Billing__c=true;
        oldCase.Prescribing_Physician__c=ctRec.Id;
        update oldCase;
        CarePreauth cpaRec=new CarePreauth(Order__c=oldCase.Id,MemberPlanId=mpRec.Id);
        insert cpaRec;
        List<Case> csList=new List<Case>();
        csList.add(oldCase);
        
        // Call the method
        Test.startTest();
        platformEventsTriggerHelper.captureEOUChanges('Case', new List<sObject>{oldCase}, new Map<Id, sObject>{oldCase.Id => oldCase});
        platformEventsTriggerHelper.captureAndPublishChangeswithChildren('Case', new List<sObject>{oldCase}, new Map<Id, sObject>{oldCase.Id => oldCase});
        
        // getServiceResourceChildRecords
        Test.stopTest();       
    }
    @isTest
    static void testgetServiceResourceChildRecords() {
        // Test data setup
        id patientRT = [Select id from recordtype where sobjecttype = 'Account' and developername = 'Patient'].id;
        Account oldAccount = new Account(FirstName = 'Old Account',LastName='Test',BrightreePTKey__c = '876784343',recordtypeid=patientRT);
        insert oldAccount;
        
        // Assign the Address to the Contact's Mailing Address field
        oldAccount.PersonMailingStreet = '123 Main St';
        oldAccount.PersonMailingCity = 'Anytown';
        oldAccount.PersonMailingState = 'CA';
        oldAccount.PersonMailingPostalCode = '12345';
        oldAccount.PersonMailingCountry = 'United States';
        update oldAccount;
        
        Profile profile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];        
        User newUser = new User(
            Username = 'sample@abc.com',
            Alias = 'testUser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            ProfileId = profile.Id
            // UserRoleId = role.Id
        );
        insert newUser;
        ServiceResource srRec= new ServiceResource(Name='Test 1',RelatedRecordId=newUser.Id,Status__c='Active');
        insert srRec;
        Test.startTest();
        platformEventsTriggerHelper.getServiceResourceChildRecords('ServiceResource', new List<sObject>{srRec});
        Test.stopTest();    
    }
    
    
    @isTest
    static void testCaptureAndPublishEOUChanges2() {
        // Test data setup
        id patientRT = [Select id from recordtype where sobjecttype = 'Account' and developername = 'Patient'].id;
        Id FacActID= [Select id from recordtype where sobjecttype = 'Account' and developername ='Facility'].Id;
        Account oldAccount = new Account(FirstName = 'Old Account',LastName='Test',BrightreePTKey__c = '876784343',recordtypeid=patientRT);
        insert oldAccount;
        Account newAccount= new Account(Name = 'Old Account');
        insert newAccount;
        // Assign the Address to the Contact's Mailing Address field
        oldAccount.PersonMailingStreet = '123 Main St';
        oldAccount.PersonMailingCity = 'Anytown';
        oldAccount.PersonMailingState = 'CA';
        oldAccount.PersonMailingPostalCode = '12345';
        oldAccount.PersonMailingCountry = 'United States';
        update oldAccount;
        MemberPlan mpRec=new MemberPlan(PrimarySecondaryTertiary = 'Primary',Coverage_Sheet_Type__c='Medicare',Status='Active',MemberId=oldAccount.Id);
        insert mpRec;
        String lifeVestRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByName().get('LifeVest CCR').getRecordTypeId();
        Case oldCase = new Case(Subject = 'Old Account',Patient__c = oldAccount.id,AccountId=oldAccount.id,RecordTypeId=lifeVestRecordTypeID);
        insert oldCase;
        oldCase.End_Of_Use_Category__c='Cancellation/Refusal';
        oldCase.WorkstationPatientID__c = '3423334343';
        oldCase.WorkstationOrderID__c = '334242';
        oldCase.End_of_Use_Date__c = system.today()-5;
        oldCase.Specific_End_Of_Use_Reason__c = 'SNF';
        oldCase.Send_to_Billing__c=true;
        oldCase.Status='New';
        oldCase.Are_you_reporting_a_death_or_injury__c='Yes';
        oldCase.Death_injury_related_to_device__c='Yes';
        oldCase.Is_the_device_being_used_under_an_IDE__c='Yes';
        oldCase.PT_monitoring_treatment_affected_delayed__c='Yes';
        update oldCase;
        List<Case> csList=new List<Case>();
        Map<Id, Case> caseMap=new Map<Id, Case>();
        csList.add(oldCase);
        caseMap.put(oldCase.Id,oldCase);
        // Call the method
        Test.startTest();
        platformEventsTriggerHelper.captureDispenseAllowed(csList,caseMap);
        platformEventsTriggerHelper.captureAndPublishChangesforBTMemo(csList,caseMap);
        platformEventsTriggerHelper.captureAndPublishChangeswithChildren('Case', new List<sObject>{oldCase}, new Map<Id, sObject>{oldCase.Id => oldCase});
        // getServiceResourceChildRecords
        Test.stopTest();       
    }
    
    @isTest
    static void testCaptureAndPublishChangesonInsert() {
        // Test data setup
        
        Account newAccount = new Account(Name = 'New Account');
        insert newAccount;
        
        // Call the method
        Test.startTest();
        platformEventsTriggerHelper.captureAndPublishChangesonInsert('Account', new List<sObject>{newAccount});
        Test.stopTest();
        
        
    }
    
    @IsTest
    static void testCaptureAndPublishChangesforSales() {
        Account patientAcc = new Account(
            FirstName = 'Patient Account',
            LastName = 'Test',
            BrightreePTKey__c = '876784343',
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Patient')
        );
        Account parentAcc = new Account(Name = 'Parent Account');
        insert new List<Account>{patientAcc, parentAcc};

        Product2 product = new Product2(Name = 'SomeProduct');
        insert product;

        Id pricebookId = Test.getStandardPricebookId();
        Pricebook2 standardPricebook = new Pricebook2(
            Id = pricebookId,
            IsActive = true
        );
        update standardPricebook;
        PricebookEntry pbe = new PricebookEntry(Pricebook2Id = standardPricebook.Id, UnitPrice = 1, Product2Id = product.Id);
        insert pbe;

        Schema.Location loc = new Schema.Location(  // have to use schema here to differentiate from System.Location type
            Name = 'PSR Location',
            LocationType = 'PSR',
            IsInventoryLocation = true,
            IsMobile = true
        );
        insert loc;

        ServiceResource sr = new ServiceResource(
            LocationId = loc.Id,
            Name = 'PSR Name Test',
            RelatedRecordId = UserInfo.getUserId()
        );
        insert sr;

        Order orderRec = new Order(
            Status = 'Draft',
            Patient_Inventory_Is_For__c = patientAcc.Id,
            Type = 'LifeVest',
            AccountId = parentAcc.Id,
            EffectiveDate=System.today(),
            Delivery_Time__c='12:00',
            PSR_to_send_inventory_to_Location__c = loc.Id
        );
        insert orderRec;
        insert new OrderItem(OrderId = orderRec.Id, PricebookEntryId = pbe.Id, UnitPrice = 1, Quantity = 1);
        
        // Call the method
        orderRec.Status = 'Activated';
        orderRec.Shipping_Address_Validated__c = true;
        Test.startTest();
        update orderRec;
        Test.stopTest();
    }

    @isTest
    static void captureDispenseAllowed(){
        Account newAccount = new Account(Name = 'New Account');
        insert newAccount;
        MemberPlan objPlan = new MemberPlan(Dispensable_MO__c=false,FRS_Target_Account__c=false,Name='Commercial test');
        objPlan.Pending__c = false;
        objPlan.Valid_Charity_Care_App_Dr_Sign__c = false;
        objPlan.Valid_Hosp_Donation_Letter_no_Dr_Sig__c = false;
        objPlan.MemberId = newAccount.Id;
        objPlan.PrimarySecondaryTertiary = 'Primary';
        
    }
    @isTest
    static void TestcaptureSendtoEpicor(){
        id patientRT = [Select id from recordtype where sobjecttype = 'Account' and developername = 'Patient'].id;
        Account newAccount = new Account(Name = 'New Account');
        insert newAccount;
        Account oldAccount = new Account(FirstName = 'Old Account',LastName='Test',BrightreePTKey__c = '876784343',recordtypeid=patientRT);
        insert oldAccount;
        oldAccount.PersonMailingStreet = '123 Main St';
        oldAccount.PersonMailingCity = 'Anytown';
        oldAccount.PersonMailingState = 'CA';
        oldAccount.PersonMailingPostalCode = '12345';
        oldAccount.PersonMailingCountry = 'United States';
        update oldAccount;
        Case oldCase = new Case(Subject = 'Old Account',Patient__c = oldAccount.id,AccountId=oldAccount.id);
        insert oldCase;
        ReturnOrder roRec= new ReturnOrder(AccountId=newAccount.Id,CaseId=oldCase.Id);
        insert roRec;
        List<ReturnOrder> roList= new List<ReturnOrder>();
        Map<Id,ReturnOrder> roMap= new Map<Id,ReturnOrder>();
        roList.add(roRec);
        roMap.put(roRec.Id,roRec);
        Test.startTest();
        platformEventsTriggerHelper.captureSendtoEpicor(roList,roMap);
        Test.stopTest();
    }
    
}
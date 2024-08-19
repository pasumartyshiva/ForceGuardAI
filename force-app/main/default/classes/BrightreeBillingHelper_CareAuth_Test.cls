@isTest
private class BrightreeBillingHelper_CareAuth_Test {
    @TestSetup
    private static void setupMethod() {

        Account accountRecord1 = new Account(
            Name = 'lastname',
            HNumber__c = '12345',
            MNumber__c = '12345',
            SNumber__c = '12345',
            ZNumber__c = '12345',
            BrightreePTKey__c = '12345',
            BrightreePTKeyLV__c = '12345',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Hospital').getRecordTypeId()
        );
        insert accountRecord1;

        // THIS SHOULD BE REQUIRED
        MemberPlan mpRec = new MemberPlan(
            PrimarySecondaryTertiary = 'Primary',
            Coverage_Sheet_Type__c = 'Medicare',
            Status = 'Active',
            MemberId = accountRecord1.Id,
            RelationshipToSubscriber = 'Self'
        );
        insert mpRec;

        Account acc = new Account(
            LastName = 'PatientName',
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Patient')
        );
        insert acc;

        Contact contactRecord1 = new Contact(
            FirstName = 'firstname',
            LastName = 'lastname',
            AccountId = accountRecord1.Id
        );
        insert contactRecord1;

        Case cas = new Case(
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Case', 'Order'),
            Service_Type__c = 'LifeVest',
            AccountId = accountRecord1.Id,
            ContactId = contactRecord1.Id,                                         // Contact Name
            Prescribing_Physician__c = contactRecord1.Id,                          // Prescribing Physician
            Dispensing_Check_Performed__c = false,                                 // Dispensing Check Performed
            Last_Check_Date__c = Datetime.now(),                                   // PECOS Last Check Date
            PECOS_PACID__c = '9638342108',                                         // PECOS PACID
            Stalled__c = false,                                                    // Stalled
            remove_orverride_ATD__c = false,                                       // remove orverride ATD
            Status = 'Device Delivery',                                            // Status
            Origin = 'E-order',                                                    // Origin
            // Facility__c = '0016w00000pE8ut',                                    // Facility
            Priority = 'Medium',                                                   // Priority
            MO_Expiration_Date__c = Date.today(),                                  // MO Expiration Date
            MO_Start_Date__c = Date.today(),                                       // MO Start Date
            IsEscalated = false,                                                   // Escalated
            MO_Received_Date_Time__c = Datetime.now(),                             // MO Received Date/Time
            AuthorizationRequired__c = 'AABF',                                     // Authorization Required
            AuthorizationStatus__c = 'Granted',                                    // Authorization Status
            Reactivation__c = false,                                               // Reactivation
            WIP_State__c = '01 Initial Intake'
        );
        insert cas;

        insert new List<Order> {
            new Order(
                AccountId = acc.Id,
                Order__c = cas.Id,
                EffectiveDate = Date.today(),
                Status = 'Draft',
                Delivery_Time__c = '9:00'
            ),
            new Order(
                AccountId = acc.Id,
                Order__c = cas.Id,
                EffectiveDate = Date.today(),
                Status = 'Draft',
                Delivery_Time__c = '9:00'
            )
        };
    }

    // @isTest
    // static void testInitializeCaseIds() {
    //     // Create test data
    //     List<Case> testCases = new List<Case>();
    //     // Add test cases to the list (you can create more as needed)
    //     // Initialize collections for caseIds, conIds, and mapcaseAccountIds
    //     Set<Id> caseIds = new Set<Id>();
    //     Set<Id> conIds = new Set<Id>();
    //     Map<Id, Id> mapcaseAccountIds = new Map<Id, Id>();

    //     // Call the method to be tested
    //     Test.startTest();
    //     BrightreeBillingHelper.InitializeCaseIds(testCases, caseIds, conIds, mapcaseAccountIds);

    //     // Assert that the collections are populated correctly
    //     System.assertEquals(testCases.size(), caseIds.size());
    //     System.assertEquals(testCases.size(), conIds.size());
    //     System.assertEquals(testCases.size(), mapcaseAccountIds.size());

    //     Test.stopTest();
    // }

    @IsTest // I would probably make this method private and test at a higher level
    private static void testInitializeOrders() {

        Set<String> taskFields = new Set<String>();
        for (Schema.SObjectField field : Schema.getGlobalDescribe().get('Case').getDescribe().fields.getMap().values()) {
            taskFields.add(String.valueOf(field));
        }

        List<Case> cases = Database.query('SELECT '+String.join(taskFields, ', ')+' FROM Case LIMIT 1');
        Map<Id, Case> caseMap = new Map<Id, Case>(cases);

        // Map<Id,List<Order>> mapOrders = new Map<Id,List<Order>>();
        // Map<Id,List<Order>> mapOrdersId = new Map<Id,List<Order>>();

        Test.startTest();
            BrightreeBillingHelper BTHelperInit = new BrightreeBillingHelper();
            BTHelperInit.BuildAndPublishSendToBilling(cases, caseMap);
            System.assertEquals(BTHelperInit.globalListWrapper.size(), cases.size());
        Test.stopTest();
    }

    @IsTest // I would probably make this method private and test at a higher level
    private static void testCaptureCasePrescriberChanges() {

        Set<String> taskFields = new Set<String>();
        for (Schema.SObjectField field : Schema.getGlobalDescribe().get('Case').getDescribe().fields.getMap().values()) {
            taskFields.add(String.valueOf(field));
        }

        List<Case> cases = Database.query('SELECT '+String.join(taskFields, ', ')+' FROM Case LIMIT 1');
        Map<Id, Case> caseMap = new Map<Id, Case>(cases);
        for(Id caseId : caseMap.keySet()) {
            Case caseRecord = caseMap.get(caseId);
            caseRecord.Able_to_Dispense_Allowed__c = !caseRecord.Able_to_Dispense_Allowed__c;
        }

        Test.startTest();
            BrightreeBillingHelper.captureCasePrescriberChanges(cases, caseMap);
        Test.stopTest();
    }
}
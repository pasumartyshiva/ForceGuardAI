@IsTest
public class BrightreeEventsCreatorContext_Test {
    @TestSetup
    private static void setupMethod() {
        Account acc = new Account(
            LastName = 'PatientName',
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Patient'),
            ZNumber__c = 'ZNUM1234',
            PersonBirthdate = Date.today(),
            PersonMailingCity = 'New York',
            PersonMailingState = 'NY'
        );
        Account facility = new Account(
            Name = 'Parent',
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Facility')
        );
        insert new List<Account>{acc, facility};

        Contact con = new Contact(
            AccountId = facility.Id,
            FirstName = 'Physician',
            LastName = 'Physician'
        );
        insert con;

        insert new MemberPlan(
            PrimarySecondaryTertiary = 'Primary',
            Coverage_Sheet_Type__c = 'Medicare',
            Status = 'Active',
            MemberId = acc.Id
        );

        Case cas = new Case(
            AccountId = acc.Id,
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Case', 'Order'),
            Service_Type__c = 'HST',
            Status = 'Device Delivery',
            SpecificReasonforDenial__c = 'Same/similar;No coverage',
            WorkstationOrderID__c = '12345',
            WorkstationPatientID__c = '67890',
            MO_Start_Date__c = Date.today(),
            Estimated_Length_Of_Need__c = 10,
            Estimated_Length_Of_Need_Units__c = 'Days',
            Prescribing_Physician__c = con.Id
        );
        insert cas;
    }
    
    @IsTest
    static void contextTest(){
        BrightreeEventsCreatorContext context = new BrightreeEventsCreatorContext();
        List<Case> cases = [SELECT AccountId, LastModifiedById FROM Case];
        Test.startTest();
        context.setStrategy(new BrightreeEventsCreatorATDImpl());
        List<Database.SaveResult> results = context.sendEvents(cases);
        Test.stopTest();
        Assert.isNotNull(results, 'Result was not successfull');
    }

    @IsTest
    static void contextTestNegative(){
        BrightreeEventsCreatorContext context = new BrightreeEventsCreatorContext();
        Test.startTest();
        context.setStrategy(new BrightreeEventsCreatorATDImpl());
        List<Database.SaveResult> results = context.sendEvents(null);
        Test.stopTest();
        Assert.isNull(results, 'Result should be failing');
    }
    
}
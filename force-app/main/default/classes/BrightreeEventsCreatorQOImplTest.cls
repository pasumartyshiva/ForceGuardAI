@isTest
private class BrightreeEventsCreatorQOImplTest {

    @TestSetup
    static void makeData(){
        Account account = new Account(
            LastName = 'lastname',
            HNumber__c = '12345',
            MNumber__c = '12345',
            SNumber__c = '12345',
            ZNumber__c = '12345',
            BrightreePTKey__c = '12345',
            BrightreePTKeyLV__c = '12345',
            Sex__c = 'Male',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Patient').getRecordTypeId()
        );
        insert account;
        Case newCase = new Case(
            AccountId = account.Id,
            Patient__c = account.Id,
            Service_Type__c = 'LifeVest',
            WIP_State__c = '01 Initial Intake',
            MO_Start_Date__c = System.Today(),
            Date_the_Doctor_Signed__c = System.Today(),
            Estimated_Length_Of_Need__c = 10,
            Second_Use__c = true,
            Second_Use_Notes__c = 'Test second use notes'
        );
        insert newCase;
    }

    @isTest
    public static void testPrepareEvents() {
        Case testCase = [
            SELECT Id, Second_Use_Notes__c, Patient__r.ZNumber__c
            FROM Case
            LIMIT 1
        ];

        List<SalesforceUpdates__e> events = new List<SalesforceUpdates__e>();

        System.runAs(new User(Id = UserInfo.getUserId())) {
            Test.startTest();
            events = new BrightreeEventsCreatorQOImpl().prepareEvents(new List<Case>{testCase});
            Test.stopTest();
        }

        System.assertEquals(1, events.size());
        System.assertEquals('Case', events[0].Object_Type__c);
        System.assertEquals('Quick Order Created', events[0].Event_Type__c);
        System.assertEquals(testCase.Id, events[0].RecordId__c);
        Assert.isTrue(events[0].ChangedFields__c.contains(testCase.Second_Use_Notes__c));
        Assert.isTrue(events[0].ChangedFields__c.contains(testCase.Patient__r.ZNumber__c));
    }
}
@isTest
private class BrightreeEventsCreatorEOrderImplTest {

@isTest
    private static void testprepareEvents() {
        Case newCase = new Case(
            Workstation_Id__c = 'workstationid'
        );
        List<Case> newCases = new List<Case>{newCase};

        Test.startTest();
        List<SalesforceUpdates__e> eventList = new List<SalesforceUpdates__e>();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            eventList = new BrightreeEventsCreatorEOrderImpl().prepareEvents(newCases);
        }
        Test.stopTest();

        System.assertEquals(1, eventList.size(), 'Event should be created.');
        System.assertEquals('Case', eventList[0].Object_Type__c, 'Object type should be "Case".');
        System.assertEquals('ZPM Eorder Received', eventList[0].Event_Type__c, 'Event type should be "ZPM Eorder Received".');
        System.assertEquals(newCase.Id, eventList[0].RecordId__c, 'RecordId should match the Case Id.');
        System.assert(eventList[0].ChangedFields__c.contains(newCase.Workstation_Id__c), 'Changed fields should contain the workstation id.');
        System.assert(eventList[0].ChangedFields__c.contains('Zoll Accepted'), 'Changed fields should contain Zoll Accepted.');
    }
}
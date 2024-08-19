@isTest
private class InvocableZPMEorderReceivedTest {

@isTest
    static void testSendZPMEorderReceivedEvents() {
        Case newCase = new Case(
            Workstation_Id__c = 'workstationid'
        );
        List<Case> newCases = new List<Case>{newCase};
        Test.startTest();
        try {
            InvocableZPMEorderReceived.sendZPMEorderReceivedEvents(newCases);
        } catch (Exception e) {
            System.assert(false, 'Should not throw any exception.');
        }
        Test.stopTest();
        System.assert(true, 'Test case is passing');
    }
}
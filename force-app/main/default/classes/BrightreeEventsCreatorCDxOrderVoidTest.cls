@isTest
private class BrightreeEventsCreatorCDxOrderVoidTest {

@isTest
    static void testBuildPayload() {
        Case newCase = new Case(
            BrightreeSalesOrderID__c = 'BrightreeSalesOrderID__c',
            BrightreePTKey__c = 'BrightreePTKey__c',
            LastModifiedDate = System.now()
        );
        Test.startTest();
        List<SalesforceUpdates__e> result = new BrightreeEventsCreatorCDxOrderVoidImpl().prepareEvents(new List<Case>{newCase});
        Test.stopTest();

        Assert.areEqual(1, result.size());
    }
}
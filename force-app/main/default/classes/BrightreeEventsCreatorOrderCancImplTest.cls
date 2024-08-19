@isTest
private class BrightreeEventsCreatorOrderCancImplTest {

@isTest
    static void testBuildPayload() {
        Case newCase = new Case(
            BrightreeSalesOrderID__c = 'BrightreeSalesOrderID__c',
            BrightreePTKey__c = 'BrightreePTKey__c',
            LastModifiedDate = System.now()
        );
        Test.startTest();
        List<SalesforceUpdates__e> result = new BrightreeEventsCreatorOrderCancImpl().prepareEvents(new List<Case>{newCase});
        Test.stopTest();

        Assert.areEqual(1, result.size());
        Assert.isTrue(result[0].ChangedFields__c.contains('{"BTSalesOrderId":"BrightreeSalesOrderID__c","BTPTKey":"BrightreePTKey__c"'));
    }
}
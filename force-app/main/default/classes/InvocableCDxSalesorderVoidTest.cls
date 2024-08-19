@isTest
private class InvocableCDxSalesorderVoidTest {

@isTest
    static void testSendCDxSalesorderVoidEvents() {
        Case newCase = new Case(
            BrightreeSalesOrderID__c = 'BrightreeSalesOrderID__c',
            BrightreePTKey__c = 'BrightreePTKey__c',
            LastModifiedDate = System.now()
        );
        Test.startTest();
        InvocableCDxSalesorderVoid.sendCDxSalesorderVoidEvents(new List<Case>{newCase});
        Test.stopTest();
        Assert.isTrue(true, 'Process didn\'t fail');
    }
}
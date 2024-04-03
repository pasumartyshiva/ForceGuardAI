@IsTest
private class CustomLookupFieldControllerTest {

    @TestSetup
    private static void testDataSetup() {
        List<Account> accounts = TestUtils.prepareAccounts(10);
        for (Account acc: accounts) {
            acc.Name += 'test';
        }
        insert accounts;
    }

    @IsTest
    private static void testGetPredefinedRecord() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Test.startTest();
        SObject account = CustomLookupFieldController.getPredefinedRecord(acc.Id, String.valueOf(Account.class));
        Test.stopTest();

        Assert.areEqual(acc.Id, account.Id);
    }

    @IsTest
    private static void testSearchLookupData() {
        Test.startTest();
        List<SObject> accounts = CustomLookupFieldController.searchLookupData('test', String.valueOf(Account.class));
        Test.stopTest();

        Assert.areEqual(10, accounts.size());
    }
}
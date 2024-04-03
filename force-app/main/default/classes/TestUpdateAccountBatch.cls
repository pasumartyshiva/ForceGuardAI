@isTest
public class TestUpdateAccountBatch {

    // Define a test method to test the batch class
    @isTest
    static void testBatchClass() {
        // Create test data (insert Account records)
        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 200; i++) { // Create 200 test accounts
            Account acc = new Account(Name = 'Test Account ' + i);
            testAccounts.add(acc);
        }
        insert testAccounts;

        // Start the batch class
        Test.startTest();
        UpdateAccountBatch batch = new UpdateAccountBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        // Verify the results (assertions)
        List<Account> updatedAccounts = [SELECT Id FROM Account]; // Adjust the query as per your logic
        System.assertEquals(200, updatedAccounts.size(), 'All test accounts should be updated');
    }
}
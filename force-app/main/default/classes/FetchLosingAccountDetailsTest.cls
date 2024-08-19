@IsTest
public class FetchLosingAccountDetailsTest {
    @TestSetup
    private static void setupTestData() {
        Id patientRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Patient').getRecordTypeId();
        List<Account> accountToInsert =new List<Account>();
        Account acc = new Account(FirstName = 'John', LastName = 'Smith', RecordTypeId = patientRecordTypeId, ZNumber__c='Test-001');
        accountToInsert.add(acc);
        Account acc1 = new Account(FirstName = 'John', LastName = 'Smith', RecordTypeId = patientRecordTypeId, ZNumber__c='Test-002');
        accountToInsert.add(acc1);
        insert accountToInsert;
    }
    
    @IsTest
    static void FetchLosingAccountDetailsTest() {
        List<Account> accounts = [SELECT Id FROM Account Limit 2];
        FetchLosingAccountDetails.FlowInputVariable fiv = new FetchLosingAccountDetails.FlowInputVariable();
        fiv.losingAccountId=accounts[0].Id;
        fiv.winningAccountId=accounts[1].Id;
        delete accounts[0];
        FetchLosingAccountDetails.getAccountZNumber(new List<FetchLosingAccountDetails.FlowInputVariable>{fiv});
    } 
}
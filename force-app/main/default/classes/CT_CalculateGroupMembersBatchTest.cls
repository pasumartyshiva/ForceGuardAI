@IsTest
private class CT_CalculateGroupMembersBatchTest {

    @TestSetup
    static void setupTestData() {
        User testUser = TestUtils.prepareUsers('System Administrator', 1)[0];
        insert testUser;

        CT_Group__c accountGrouping = new CT_Group__c(
                Name = 'Test Account Group',
                CT_Object__c = 'Account',
                CT_IsActive__c = true);
        insert accountGrouping;

        insert new CT_UserinGroup__c(CT_User__c = testUser.Id, CT_Group__c = accountGrouping.Id);

        List<Account> accounts = TestUtils.prepareAccounts(10);
        insert accounts;

        List<CT_GroupMember__c> members = new List<CT_GroupMember__c>();
        for (Integer i = 0; i < 5; i++) {
            members.add(new CT_GroupMember__c(
                    CT_Group__c = accountGrouping.Id,
                    CT_Account__c = accounts[i].Id,
                    RecordTypeId = CT_GroupingSharingService.accountGroupMemberRT));
        }
        insert members;
    }

    @IsTest
    static void testBehavior() {
        CT_Group__c grouping = [
                SELECT Id, CT_Logic__c, CT_Object__c, CT_IsRunningAddAllCalculation__c, CT_CalculateCreateSharing__c, CT_CalculateDeleteSharing__c
                FROM CT_Group__c
                LIMIT 1
        ];

        Test.startTest();
        grouping.CT_IsRunningAddAllCalculation__c = true;
        update grouping;

        Database.executeBatch(new CT_CalculateGroupMembersBatch('Select Id From Account', grouping));
        Test.stopTest();

        List<Account> accounts = [SELECT Id FROM Account];
        List<CT_GroupMember__c> members = [SELECT Id FROM CT_GroupMember__c];
        Assert.areEqual(accounts.size(), members.size());

        grouping = [
                SELECT Id, CT_Logic__c, CT_Object__c, CT_IsRunningAddAllCalculation__c, CT_CalculateCreateSharing__c, CT_CalculateDeleteSharing__c
                FROM CT_Group__c
                LIMIT 1
        ];
        Assert.isFalse(grouping.CT_IsRunningAddAllCalculation__c);
    }
}
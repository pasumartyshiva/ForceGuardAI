@IsTest
private class CT_DeleteEmptyGroupMembersBatchTest {

    @TestSetup
    private static void setupTestData() {
        User testUser = TestUtils.prepareUsers('System Administrator', 1)[0];
        insert testUser;

        CT_Group__c accountGrouping = new CT_Group__c(
                Name = 'Test Account Group',
                CT_Object__c = 'Account',
                CT_IsActive__c = true);
        insert accountGrouping;

        insert new CT_UserinGroup__c(CT_User__c = testUser.Id, CT_Group__c = accountGrouping.Id);

        List<CT_GroupMember__c> members = new List<CT_GroupMember__c>();
        for (Integer i = 0; i < 10; i++) {
            members.add(new CT_GroupMember__c(
                    CT_Group__c = accountGrouping.Id,
                    RecordTypeId = CT_GroupingSharingService.accountGroupMemberRT));
        }
        insert members;
    }

    @IsTest
    static void testBatch() {
        Test.startTest();
        Database.executeBatch(new CT_DeleteEmptyGroupMembersBatch());
        Test.stopTest();

        List<CT_GroupMember__c> members = [SELECT Id FROM CT_GroupMember__c];
        Assert.isTrue(members.isEmpty());
    }
}
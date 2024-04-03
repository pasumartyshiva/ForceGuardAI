@IsTest
private class CT_GroupingSharingServiceTest {

    @TestSetup
    private static void setupTestData() {
        CT_GroupingOrgSettings__c setting = new CT_GroupingOrgSettings__c();
        setting.BatchScopeSize__c = 14;
        setting.DeleteBatchScopeSize__c = 50;
        insert setting;

        User testUser = TestUtils.prepareUsers('System Administrator', 1)[0];
        insert testUser;

        CT_Group__c accountGrouping = new CT_Group__c(
                Name = 'Test Account Group',
                CT_Object__c = 'Account',
                CT_IsActive__c = true);
        insert accountGrouping;

        CT_Group__c contactGrouping = new CT_Group__c(
                Name = 'Test Account Group',
                CT_Object__c = 'Contact',
                CT_IsActive__c = true);
        insert contactGrouping;

        insert new CT_UserinGroup__c(CT_User__c = testUser.Id, CT_Group__c = accountGrouping.Id);
        insert new CT_UserinGroup__c(CT_User__c = testUser.Id, CT_Group__c = contactGrouping.Id);

        List<Account> accounts = TestUtils.prepareAccounts(10);
        insert accounts;
        List<Contact> contacts = TestUtils.prepareContacts(accounts[0].Id, 10);
        insert contacts;

        List<CT_GroupMember__c> members = new List<CT_GroupMember__c>();
        for (Integer i = 0; i < 10; i++) {
            members.add(new CT_GroupMember__c(
                    CT_Group__c = accountGrouping.Id,
                    CT_Account__c = accounts[i].Id,
                    RecordTypeId = CT_GroupingSharingService.accountGroupMemberRT));
            members.add(new CT_GroupMember__c(
                    CT_Group__c = contactGrouping.Id,
                    CT_Contact__c = contacts[i].Id,
                    RecordTypeId = CT_GroupingSharingService.contactGroupMemberRT));
        }
        insert members;
    }

    /**********
    GroupMember trigger functions
    **********/

    @IsTest
    static void testCheckGroupMemberUniqueness() {
        Account account = [SELECT Id FROM Account LIMIT 1];
        CT_GroupMember__c member1 = [
                SELECT Id
                FROM CT_GroupMember__c
                WHERE CT_Account__c != :account.Id
                AND CT_Account__c != NULL
                LIMIT 1
        ];
        member1.CT_Account__c = account.Id;

        Contact contact = [SELECT Id FROM Contact LIMIT 1];
        CT_GroupMember__c member2 = [
                SELECT Id
                FROM CT_GroupMember__c
                WHERE CT_Contact__c != :contact.Id
                AND CT_Contact__c != NULL
                LIMIT 1
        ];
        member2.CT_Contact__c = contact.Id;

        List<CT_GroupMember__c> members = new List<CT_GroupMember__c>{
                member1, member2
        };

        String errorMsg;
        try {
            update members;
        } catch (Exception e) {
            errorMsg = e.getMessage();
        }
        Assert.isNotNull(errorMsg);
    }

    /**********
    UserInGroup trigger functions
    **********/

    @IsTest
    static void testValidateUserInGroupUniqueness() {
        CT_UserinGroup__c userInGroup = [SELECT Id, CT_User__c, CT_Group__c FROM CT_UserinGroup__c LIMIT 1];

        String errorMsg;
        try {
            insert new CT_UserinGroup__c(
                    CT_User__c = userInGroup.CT_User__c,
                    CT_Group__c = userInGroup.CT_Group__c
            );
        } catch (Exception e) {
            errorMsg = e.getMessage();
        }
        Assert.isNotNull(errorMsg);
    }

    @IsTest
    static void testPreventUserChanging() {
        CT_UserinGroup__c userInGroup = [SELECT Id, CT_User__c, CT_Group__c FROM CT_UserinGroup__c LIMIT 1];

        User newUser = TestUtils.prepareUsers('System Administrator', 1)[0];
        insert newUser;

        String errorMsg = null;
        try {
            userInGroup.CT_User__c = newUser.Id;
            update userInGroup;
        } catch (Exception e) {
            errorMsg = e.getMessage();
        }
        Assert.isNotNull(errorMsg);
    }

    @IsTest
    static void testPreventOwnerUITDeletion() {
        CT_UserinGroup__c userInGroup = [
                SELECT Id
                FROM CT_UserinGroup__c
                WHERE CT_User__c IN (SELECT OwnerId FROM CT_Group__c)
                LIMIT 1
        ];

        String errorMsg = null;
        try {
            delete userInGroup;
        } catch (Exception e) {
            errorMsg = e.getMessage();
        }
        Assert.isNotNull(errorMsg);
    }

    @IsTest
    static void testCreateSharesForNewUser() {
        CT_UserinGroup__c userInGroup = [SELECT Id, CT_User__c, CT_Group__c FROM CT_UserinGroup__c LIMIT 1];
        User adminUser = [SELECT Id FROM User WHERE Id = :userInGroup.CT_User__c LIMIT 1];

        System.runAs(adminUser) {
            User newUser = TestUtils.prepareUsers('Territory Manager', 1)[0];
            insert newUser;
            PermissionSet groupPermissionSet = [SELECT Id FROM PermissionSet WHERE Name = 'CT_Grouping_Read_Only_access'];
            insert new PermissionSetAssignment(PermissionSetId = groupPermissionSet.Id, AssigneeId = newUser.Id);
        }

        Test.startTest();
        User testUser = [SELECT Id FROM User WHERE Id IN (SELECT AssigneeId FROM PermissionSetAssignment WHERE PermissionSet.Name = 'CT_Grouping_Read_Only_access') LIMIT 1];
        insert new CT_UserinGroup__c(CT_Group__c = userInGroup.CT_Group__c, CT_User__c = testUser.Id);
        Test.stopTest();

        List<UserRecordAccess> userRecordAccesses = [
                SELECT RecordId
                FROM UserRecordAccess
                WHERE RecordId = :userInGroup.Id
                AND UserId = :testUser.Id
                AND HasReadAccess = TRUE
        ];
        Assert.isFalse(userRecordAccesses.isEmpty());
    }

    @IsTest
    static void testDeleteSharesForUser() {
        CT_UserinGroup__c userInGroup = [SELECT Id, CT_User__c, CT_Group__c FROM CT_UserinGroup__c LIMIT 1];
        User adminUser = [SELECT Id FROM User WHERE Id = :userInGroup.CT_User__c LIMIT 1];

        System.runAs(adminUser) {
            User newUser = TestUtils.prepareUsers('Territory Manager', 1)[0];
            insert newUser;
            PermissionSet groupPermissionSet = [SELECT Id FROM PermissionSet WHERE Name = 'CT_Grouping_Read_Only_access'];
            insert new PermissionSetAssignment(PermissionSetId = groupPermissionSet.Id, AssigneeId = newUser.Id);
        }

        Test.startTest();
        User testUser = [SELECT Id FROM User WHERE Id IN (SELECT AssigneeId FROM PermissionSetAssignment WHERE PermissionSet.Name = 'CT_Grouping_Read_Only_access') LIMIT 1];
        CT_UserinGroup__c testUserInGroup = new CT_UserinGroup__c(CT_Group__c = userInGroup.CT_Group__c, CT_User__c = testUser.Id);
        insert testUserInGroup;

        List<UserRecordAccess> userRecordAccesses = [
                SELECT RecordId
                FROM UserRecordAccess
                WHERE RecordId = :userInGroup.Id
                AND UserId = :testUser.Id
                AND HasReadAccess = TRUE
        ];
        Assert.isFalse(userRecordAccesses.isEmpty());

        delete testUserInGroup;
        Test.stopTest();

        userRecordAccesses = [
                SELECT RecordId
                FROM UserRecordAccess
                WHERE RecordId = :testUserInGroup.Id
                AND UserId = :testUserInGroup.CT_User__c
                AND HasReadAccess = TRUE
        ];
        Assert.isTrue(userRecordAccesses.isEmpty());
    }

    /**********
    Group trigger functions
    **********/

    @IsTest
    static void testCheckIfChangingObjectPossible() {
        CT_Group__c grouping = [SELECT Id FROM CT_Group__c WHERE CT_Object__c = 'Account' LIMIT 1];

        String errorMsg;
        try {
            grouping.CT_Object__c = 'Contact';
            update grouping;
        } catch (Exception e) {
            errorMsg = e.getMessage();
        }
        Assert.isNotNull(errorMsg);
    }

    @IsTest
    static void testCreateUserInGroupForOwner() {
        CT_Group__c grouping = [SELECT OwnerId FROM CT_Group__c LIMIT 1];
        CT_UserinGroup__c userInGroup = [SELECT Id, CT_User__c FROM CT_UserinGroup__c WHERE CT_User__c = :grouping.OwnerId LIMIT 1];

        Assert.areEqual(userInGroup.CT_User__c, grouping.OwnerId);
    }

    /**********
    SObject trigger functions
    **********/

    @IsTest
    public static void testDeleteGroupMembers() {
        List<Contact> contacts = [SELECT Id FROM Contact];
        delete contacts;
        List<CT_GroupMember__c> members = [SELECT Id FROM CT_GroupMember__c WHERE CT_Contact__c != NULL];
        Assert.isTrue(members.isEmpty());

        List<Account> accounts = [SELECT Id FROM Account];
        delete accounts;
        members = [SELECT Id FROM CT_GroupMember__c WHERE CT_Account__c != NULL];
        Assert.isTrue(members.isEmpty());
    }
}
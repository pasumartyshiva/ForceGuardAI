@IsTest
private class HierarchySharingServiceTest {
    private static final String TEST_OWNER_USER = 'HierarchySharingServiceTest_Owner';
    private static final String TEST_TERRITORY_MANAGER_USER = 'HierarchySharingServiceTest_Territory_Manager';
    private static final String TEST_MAIN_MANAGER_USER = 'HierarchySharingServiceTest_Main_Manager';
    private static final String TEST_CEO_USER = 'HierarchySharingServiceTest_CEO';

    @TestSetup
    private static void setupTestData() {
        List<User> testUsers = TestUtils.prepareUsers(new Constants.ProfileSObject().NAME_SYSTEM_ADMINISTRATOR, 4);
        testUsers[3].IsActive = false;
        insert testUsers;

        User recordOwner = testUsers[0];
        User territoryManager = testUsers[1];
        User mainManager = testUsers[2];
        User ceo = testUsers[3];

        recordOwner.ManagerId = territoryManager.Id;
        recordOwner.LastName = TEST_OWNER_USER;

        territoryManager.ManagerId = mainManager.Id;
        territoryManager.LastName = TEST_TERRITORY_MANAGER_USER;

        mainManager.LastName = TEST_MAIN_MANAGER_USER;
        mainManager.ManagerId = ceo.Id;

        ceo.LastName = TEST_CEO_USER;

        update recordOwner;
        update territoryManager;
        update mainManager;
        update ceo;

        Field_Coaching_Report__c report = new Field_Coaching_Report__c(Field_Ride_Date__c = System.today(), OwnerId = recordOwner.Id);
        insert report;
    }

    @IsTest
    static void testSharesOnFCRCreation() {
        Assert.areEqual(2, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());
    }

    @IsTest
    static void testSharesOnFCROwnerChange() {
        User terrManager = [SELECT Id FROM User WHERE LastName = :TEST_TERRITORY_MANAGER_USER LIMIT 1];
        Field_Coaching_Report__c report = [SELECT Id FROM Field_Coaching_Report__c LIMIT 1];

        Assert.areEqual(2, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());

        Test.startTest();
        report.OwnerId = terrManager.Id;
        update report;
        Test.stopTest();

        Assert.areEqual(1, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());
    }

    @IsTest
    static void testSharesOnFCRDeletion() {
        Field_Coaching_Report__c report = [SELECT Id FROM Field_Coaching_Report__c LIMIT 1];

        Assert.areEqual(2, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());

        Test.startTest();
        delete report;
        Test.stopTest();

        Assert.areEqual(0, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());
    }

    @IsTest
    static void testSharesOnFCRUndeletion() {
        Field_Coaching_Report__c report = [SELECT Id FROM Field_Coaching_Report__c LIMIT 1];

        Assert.areEqual(2, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());

        Test.startTest();
        delete report;
        Assert.areEqual(0, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());
        undelete report;
        Test.stopTest();

        Assert.areEqual(2, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());
    }

    @IsTest
    static void testSharesOnUserManagerIdChange() {
        User owner = [SELECT Id FROM User WHERE LastName = :TEST_OWNER_USER LIMIT 1];
        User mainManager = [SELECT Id FROM User WHERE LastName = :TEST_MAIN_MANAGER_USER LIMIT 1];

        Assert.areEqual(2, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());

        Test.startTest();
        owner.ManagerId = mainManager.Id;
        update owner;
        Test.stopTest();

        Assert.areEqual(1, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());
    }

    @IsTest
    static void testSharesOnUserManagerDeactivation() {
        Assert.areEqual(2, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());

        Test.startTest();
        User terrManager = [SELECT Id FROM User WHERE LastName = :TEST_TERRITORY_MANAGER_USER LIMIT 1];
        terrManager.IsActive = false;
        update terrManager;
        Test.stopTest();

        Assert.areEqual(0, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());
    }

    @IsTest
    static void testSharesOnUserManagerActivation() {
        Assert.areEqual(2, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());

        Test.startTest();
        User terrManager = [SELECT Id FROM User WHERE LastName = :TEST_CEO_USER LIMIT 1];
        terrManager.IsActive = true;
        update terrManager;
        Test.stopTest();

        Assert.areEqual(3, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());
    }

    @IsTest
    static void testHierarchyCreationBatch() {
        List<Field_Coaching_Report__Share> shares = [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'];
        Assert.areEqual(2, shares.size());
        delete shares;

        Assert.areEqual(0, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());

        Test.startTest();
        HierarchySharingBatch.runCreateSharingBatch(String.valueOf(Field_Coaching_Report__c.class));
        Test.stopTest();

        Assert.areEqual(2, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());
    }

    @IsTest
    static void testHierarchyDeletionBatch() {
        Assert.areEqual(2, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());

        Test.startTest();
        HierarchySharingBatch.runDeleteSharingBatch(String.valueOf(Field_Coaching_Report__c.class));
        Test.stopTest();

        Assert.areEqual(0, [SELECT Id FROM Field_Coaching_Report__Share WHERE RowCause = 'Manual'].size());
    }
}
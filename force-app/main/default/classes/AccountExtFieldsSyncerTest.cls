@IsTest
private class AccountExtFieldsSyncerTest {
    @TestSetup
    private static void setupMethod() {
        Account acc = new Account(
            LastName = 'PatientName',
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Patient'),
            BrightreePTKeyLV__c = '1234',
            BrightreePTKey__c = '5678'
        );
        Account acc2 = new Account(
            LastName = 'Patient2',
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Patient'),
            BrightreePTKeyLV__c = 'ABCD',
            BrightreePTKey__c = 'EFGH'
        );
        insert new List<Account>{acc, acc2};

        insert new List<MemberPlan> {
            new MemberPlan(
                PrimarySecondaryTertiary = 'Primary',
                Coverage_Sheet_Type__c = 'Medicare',
                Status = 'Active',
                MemberId = acc.Id
            ),
            new MemberPlan(
                PrimarySecondaryTertiary = 'Primary',
                Coverage_Sheet_Type__c = 'Medicare',
                Status = 'Active',
                MemberId = acc2.Id
            )
        };
    }

    @IsTest
    static void testBehaviour() {
        Account acc = [SELECT Id FROM Account WHERE LastName = 'PatientName'];
        Case cas = new Case(
            AccountId = acc.Id,
            Service_Type__c = 'LifeVest',
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Case', 'Order')
        );
        insert cas;

        cas = [SELECT BrightreePTKeyLV__c, BrightreePTKey__c FROM Case WHERE Id = :cas.Id];
        Assert.areEqual('1234', cas.BrightreePTKeyLV__c);
        Assert.areEqual(null, cas.BrightreePTKey__c);

        cas.Service_Type__c = 'HFMS';
        update cas;
        cas = [SELECT BrightreePTKeyLV__c, BrightreePTKey__c FROM Case WHERE Id = :cas.Id];
        Assert.areEqual(null, cas.BrightreePTKeyLV__c);
        Assert.areEqual('5678', cas.BrightreePTKey__c);

        acc.BrightreePTKey__c = '9012';
        update acc;
        cas = [SELECT BrightreePTKeyLV__c, BrightreePTKey__c FROM Case WHERE Id = :cas.Id];
        Assert.areEqual(null, cas.BrightreePTKeyLV__c);
        Assert.areEqual('9012', cas.BrightreePTKey__c);

        cas.AccountId = [SELECT Id FROM Account WHERE LastName = 'Patient2'].Id;
        cas.Service_Type__c = 'LifeVest';
        update cas;
        cas = [SELECT BrightreePTKeyLV__c, BrightreePTKey__c FROM Case WHERE Id = :cas.Id];
        Assert.areEqual('ABCD', cas.BrightreePTKeyLV__c);
        Assert.areEqual(null, cas.BrightreePTKey__c);
    }
}
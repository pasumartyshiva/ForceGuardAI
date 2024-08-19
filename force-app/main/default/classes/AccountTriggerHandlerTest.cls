@IsTest
private class AccountTriggerHandlerTest {
    @TestSetup
    private static void setupMethod() {
        insert new List<Account> {
            new Account(
                Name = 'Parent',
                RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Facility')
            ),
            new Account(
                Name = 'Child1',
                RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Facility')
            )
        };
    }

    @IsTest
    private static void testAccountCount() {
        Account parentAcc = [SELECT Id, Total_Child_Accounts__c FROM Account WHERE Name = 'Parent'];

        // test insert
        Account child2 = new Account(
            Name = 'Child2',
            ParentId = parentAcc.Id,
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Facility')
        );
        insert child2;
        parentAcc = [SELECT Id, Total_Child_Accounts__c FROM Account WHERE Name = 'Parent'];
        Assert.areEqual(1, parentAcc.Total_Child_Accounts__c);

        // test update
        Account child1 = [SELECT Id  FROM Account WHERE Name = 'Child1'];
        child1.ParentId = parentAcc.Id;
        update child1;
        parentAcc = [SELECT Id, Total_Child_Accounts__c FROM Account WHERE Name = 'Parent'];
        Assert.areEqual(2, parentAcc.Total_Child_Accounts__c);

        // test delete
        delete child1;
        parentAcc = [SELECT Id, Total_Child_Accounts__c FROM Account WHERE Name = 'Parent'];
        Assert.areEqual(1, parentAcc.Total_Child_Accounts__c);

        // test undelete
        undelete child1;
        parentAcc = [SELECT Id, Total_Child_Accounts__c FROM Account WHERE Name = 'Parent'];
        Assert.areEqual(2, parentAcc.Total_Child_Accounts__c);
    }
}
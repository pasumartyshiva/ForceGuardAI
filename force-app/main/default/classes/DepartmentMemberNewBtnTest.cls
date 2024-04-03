/**
 * @date 24.03.2023
 */
@IsTest
private class DepartmentMemberNewBtnTest {

    @IsTest
    static void shouldReturnContactsByAccountId() {
        //Given
        List<Contact> actualContacts;
        Account account;
        account = TestUtils.prepareAccounts(1)[0];
        insert account;

        insert TestUtils.prepareContacts(account.Id, 5);
        Department__c department = TestUtils.prepareDepartments(account.Id, 1)[0];

        //When
        actualContacts = DepartmentMemberNewBtn.getContactsByAccountId(account.Id, department.Id);

        //Then
        Assert.areEqual(5, actualContacts.size(), '5 Contact records should have been returned');

        for (Contact contact : actualContacts) {
            Assert.isTrue(contact.Name != null, 'Contact name should be filled');
        }
    }

    @IsTest
    static void shouldReturnDepartmentsByAccountId() {
        //Given
        List<Department__c> actualDepartments;
        Account account;
        account = TestUtils.prepareAccounts(1)[0];
        insert account;

        insert TestUtils.prepareDepartments(account.Id, 5);

        //When
        actualDepartments = DepartmentMemberNewBtn.getDepartmentsByAccountId(account.Id);

        //Then
        Assert.areEqual(5, actualDepartments.size(), '5 Department__c records should have been returned');

        for (Department__c department : actualDepartments) {
            Assert.isTrue(department.Name != null, 'Contact name should be filled');
        }
    }

    @IsTest
    static void shouldReturnAccountIdOfContact() {
        //Given
        String accId;
        Account account;
        account = TestUtils.prepareAccounts(1)[0];
        insert account;
        Contact contact = TestUtils.prepareContacts(account.Id, 1)[0];
        insert contact;

        //When
        accId = DepartmentMemberNewBtn.getAccountIdFromPredefinedContact(contact.Id);

        //Then
        Assert.areEqual(account.Id, accId, 'Should return account Id from contact');
    }

    @IsTest
    static void shouldReturnAccountIdOfDepartment() {
        //Given
        Department__c department;
        String accountId;
        Account account = TestUtils.prepareAccounts(1)[0];
        insert account;

        department = TestUtils.prepareDepartments(account.Id, 1)[0];
        insert department;

        //When
        accountId = DepartmentMemberNewBtn.getAccountIdFromPredefinedDepartment(department.Id);

        //Then
        Assert.areEqual(department.Account__c, accountId, 'Should return account Id from department');
    }

    @IsTest
    static void shouldReturnAllContacts() {
        //Given
        List<Contact> contacts;
        Account account = TestUtils.prepareAccounts(1)[0];
        insert account;
        insert TestUtils.prepareContacts(account.Id, 5);

        //When
        contacts = DepartmentMemberNewBtn.getAllContactRecords();

        //Then
        Assert.areEqual(5, contacts.size(), '5 contacts should have returned');
    }

    @IsTest
    static void shouldReturnAllDepartments() {
        //Given
        List<Department__c> departments;
        Account account = TestUtils.prepareAccounts(1)[0];
        insert account;
        insert TestUtils.prepareDepartments(account.Id, 5);

        //When
        departments = DepartmentMemberNewBtn.getAllDepartmentRecords();

        //Then
        Assert.areEqual(5, departments.size(), '5 departments should have returned');
    }

    @IsTest
    static void shouldReturnPredefinedRecord() {
        //Given
        SObject sObj;
        Account account;
        account = TestUtils.prepareAccounts(1)[0];
        insert account;
        //When
        sObj= DepartmentMemberNewBtn.getPredefinedRecord(account.Id, 'Account');


        //Then
        Assert.areEqual(account.Id, sObj.Id, 'Account record should have returned');
    }

    @IsTest
    static void shouldSaveDepartmentMember() {
        //Given
        String departmentMemberId;
        Account account = TestUtils.prepareAccounts(1)[0];
        insert account;

        Contact contact = TestUtils.prepareContacts(account.Id, 1)[0];
        insert contact;

        Department__c department = TestUtils.prepareDepartments(account.Id, 1)[0];
        insert department;

        //When
        departmentMemberId = DepartmentMemberNewBtn.saveRecord(contact.Id, department.Id);
        
        //Then
        Assert.areEqual(
                Department_Member__c.SObjectType,
                Id.valueOf(departmentMemberId).getSobjectType(),
                'Department_Member__c Id should have returned'
        );

        List<Department_Member__c> departmentMembers = [SELECT Id FROM Department_Member__c];
        Assert.areEqual(1, departmentMembers.size(), '1 Department_Member__c record should have been created');
    }
}
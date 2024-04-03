@IsTest
private class NewContactFromNPIControllerTest {
    @IsTest
    static void testCreateSObject() {
        Account account = TestUtils.prepareAccounts(1)[0];
        insert account;

        RecordType recordType = [SELECT Id FROM RecordType WHERE SobjectType = 'Contact' LIMIT 1];
        String contactData = JSON.serialize(new Map<String, Object>{
                'FirstName' => 'Test',
                'LastName' => 'Contact',
                'AccountId' => account.Id
        });

        Test.startTest();
        NewContactFromNPIController.createSObject(recordType.Id, contactData);
        Test.stopTest();

        List<Contact> contacts = [SELECT Id FROM Contact];
        Assert.isFalse(contacts.isEmpty());
    }

    @IsTest
    static void testCreateSObjectWithError() {
        Account account = TestUtils.prepareAccounts(1)[0];
        insert account;
        insert new Contact(
                FirstName = 'Test',
                LastName = 'Contact',
                AccountId = account.Id
        );

        RecordType recordType = [SELECT Id FROM RecordType WHERE SobjectType = 'Contact' LIMIT 1];
        String contactData = JSON.serialize(new Map<String, Object>{
                'FirstName' => 'Test',
                'LastName' => 'Contact',
                'AccountId' => account.Id
        });

        Test.startTest();
        Map<String, Object> response = NewContactFromNPIController.createSObject(recordType.Id, contactData);
        Test.stopTest();

        Assert.isFalse((Boolean) response.get('isSuccess'));
        Assert.isNotNull(((Map<String, Object>) response.get('result')).containsKey('duplicateIds'));
    }

    @IsTest
    static void testGetLayoutMarkup() {
        Test.startTest();
        Map<String, Object> result = NewContactFromNPIController.getLayoutMarkup('Contact Layout');
        Test.stopTest();

        Assert.isNotNull(result.get('markup'));
        Assert.isNotNull(result.get('fieldWrappers'));
    }
}
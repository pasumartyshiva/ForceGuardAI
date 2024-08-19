@isTest
public class RecordReassignmentTest {

@isTest
static void testReassignOwner() {
// Create test user
User testUser = new User(
Username = 'testuser@example.com',
LastName = 'Test',
Email = 'testuser@example.com',
Alias = 'tuser',
TimeZoneSidKey = 'America/Los_Angeles',
LocaleSidKey = 'en_US',
EmailEncodingKey = 'UTF-8',
ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
LanguageLocaleKey = 'en_US'
);
insert testUser;

// Create another test user to reassign the record to
User newUser = new User(
Username = 'newuser@example.com',
LastName = 'New',
Email = 'newuser@example.com',
Alias = 'nuser',
TimeZoneSidKey = 'America/Los_Angeles',
LocaleSidKey = 'en_US',
EmailEncodingKey = 'UTF-8',
ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
LanguageLocaleKey = 'en_US'
);
insert newUser;
// Create a test record (e.g., Account)
Account testAccount = new Account(
Name = 'Test Account',
OwnerId = testUser.Id
);
insert testAccount;
// Prepare the request
RecordReassignment.ReassignOwnerRequest request = new RecordReassignment.ReassignOwnerRequest();
request.recordId = testAccount.Id;
request.userId = newUser.Id;
List<RecordReassignment.ReassignOwnerRequest> requests = new List<RecordReassignment.ReassignOwnerRequest>();
requests.add(request);
// Call the method
Test.startTest();
RecordReassignment.reassignOwner(requests);
Test.stopTest();
// Verify the ownership has been reassigned
Account updatedAccount = [SELECT Id, OwnerId FROM Account WHERE Id = :testAccount.Id];
System.assertEquals(newUser.Id, updatedAccount.OwnerId, 'The record owner should be reassigned to the new user.');
}
}
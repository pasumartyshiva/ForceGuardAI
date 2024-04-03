@IsTest
public class CloneFileServiceTest {
    @TestSetup
    static void makeData(){
        List<Account> accounts = TestUtils.prepareAccounts(10);
        insert accounts;
        List<Contact> contacts = TestUtils.prepareContacts(accounts[0].Id, 10);
        insert contacts;
        
        Task accTask = new Task();
        accTask.ActivityDate = Date.today();
        accTask.Subject = 'Sample Task';
        accTask.OwnerId = UserInfo.getUserId();
        accTask.Status = 'Pending';
        accTask.WhoId = contacts[0].Id;
        insert accTask;

        ContentVersion cv=new Contentversion();
        cv.title='file related to a task';
        cv.PathOnClient ='test';
        cv.versiondata=EncodingUtil.base64Decode('This is version data');
        insert cv;

        cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];

        ContentDocumentLink link = new ContentDocumentLink();
        link.ContentDocumentId = cv.ContentDocumentId;
        link.LinkedEntityId = accTask.Id;
        link.ShareType = 'I';
        link.Visibility = 'AllUsers';

        insert link;
    }

    @IsTest
    static void cloneTaskFiles(){
        List<Account> accounts = TestUtils.prepareAccounts(10);
        insert accounts;
        List<Contact> contacts = TestUtils.prepareContacts(accounts[0].Id, 10);
        insert contacts;
        Task taskToClone = [SELECT Id FROM Task LIMIT 1];
        List<ContentDocumentLink> linksToOldTask = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :taskToClone.Id];
        Task newTask = new Task();
        newTask.WhoId = contacts[0].Id;
        insert newTask; 
        List<CloneFileService.RequestObj> requests = new List<CloneFileService.RequestObj>();
        CloneFileService.RequestObj request = new CloneFileService.RequestObj();
        request.SourceTaskId = taskToClone.Id;
        request.TargetTaskId = newTask.Id; 
        requests.add(request);

        Test.startTest();
        CloneFileService.cloneTaskFiles(requests);
        Test.stopTest();

        List<ContentDocumentLink> linksToNewTask = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :newTask.Id];

        System.assertEquals(linksToOldTask.size(), linksToNewTask.size(), 'The number of cloned files does not equal the number of files on the original task.');
    }
}
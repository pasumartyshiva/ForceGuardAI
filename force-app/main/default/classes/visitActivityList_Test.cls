@IsTest
public class visitActivityList_Test {
   
    @TestSetup
    static void dataSetup() {
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
        User u = new User(Alias='standt', Email=UserInfo.getUserEmail(), 
            EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
            LocaleSidKey='en_US', ProfileId = p.Id, 
            TimeZoneSidKey='America/New_York', UserName='standarduser@zoll.com');
        insert u;
        Id uId = u.Id;
        System.debug('# UserId='+uId+', email='+UserInfo.getUserEmail());
        
        Account a = new Account(OwnerId=uId, Name='Test Account Visit Activity');
        insert a;
        Id aId = a.Id;
        
		String vaRecType = Schema.SObjectType.Visit_Activity__c.getRecordTypeInfosByName().get('Resus').getRecordTypeId();
		RecordType rt = [SELECT id FROM RecordType WHERE SobjectType = 'Visit_Activity__c' AND Name = 'Resus'];
		Visit_Activity__c va = new Visit_Activity__c(Account__c=aId, RecordTypeId=vaRecType, 		
			Activity_Date__c=Date.today().addDays(-1), Activity__c='Meeting', 
			Notes__c='Testing 123');
		insert va;
		System.debug('# vaId='+va.Id);
    }
    
    public static testMethod void testGetList() {
        
        Test.startTest();
		Account acc = [SELECT id FROM Account WHERE Name = 'Test Account Visit Activity'];
        List<visitActivityList.DataTableWrapper> vaList = visitActivityList.getVisitList(acc.id);
        Test.stopTest();

		visitActivityList.DataTableWrapper vaRecord = vaList[0];
        System.assertEquals('Meeting', vaRecord.activity);     
    }

}
@isTest
public class ContentDocumentLinkHelperTest {
    
    @testsetup
    public static void testDataSetUp(){
        Account acc = new Account(
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Patient'),
            LastName = 'TestName',
            PersonMailingCity = 'New York',
            PersonMailingState = 'NY'
        );
        insert acc;

        Case ccr= TestUtils.prepareCCR();
        ccr.AccountId = acc.Id;
        insert ccr;
    }
    
    @isTest
    public static void testMethod1(){
        Test.startTest();
        Account accA =new Account(Name='Demo');
        insert accA ;
        Account accA1 =new Account(Name='Demo',ParentId=accA.Id);
        insert accA1 ;
        ContentVersion content=new ContentVersion(); 
        content.Title='Header_Picture1'; 
        content.PathOnClient='/' + content.Title + '.jpg'; 
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        //content.LinkedEntityId=sub.id;
        content.origin = 'H';
        insert content;
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=accA.id;
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: content.id].contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
        delete contentlink;
        Test.stopTest();
    }  
    
    @isTest
    public static void testupdateCase(){
        Test.startTest();
        Case ccr = [Select Id from Case where origin = 'Email'];
        ContentVersion objCntNote = new ContentVersion();
        objCntNote.Title = 'Test Content Note';
        objCntNote.PathOnClient = objCntNote.Title + '.snote';
        objCntNote.VersionData = Blob.valueOf('Test Content Note');
        objCntNote.FirstPublishLocationId = ccr.Id;
        insert objCntNote;
        Test.stopTest();
        Case updatedCcr = [Select Id,Days_Since_Note__c  from Case where Id=:ccr.Id];
        System.assertEquals(0,updatedCcr.Days_Since_Note__c,'Days Since Note field should be updated with 0.');
    } 
    
}
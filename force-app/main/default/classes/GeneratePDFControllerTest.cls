@IsTest
public with sharing class GeneratePDFControllerTest {
    static final string VFURL = '/apex/BusinessPlan?id=';
    @TestSetup
    static void setup(){
        Opportunity opp = new Opportunity();
        opp.Name = 'New Opp!';
        opp.StageName = 'Qualification';
        opp.CloseDate = Date.today();
        insert opp; 

        Quote q = new Quote();
        q.Name = 'Test Quote'; 
        q.OpportunityId = opp.Id; 
        insert q; 
    }

    @isTest
    static void testPDFAttachment(){
        Id quoteId = [SELECT Id FROM Quote LIMIT 1].Id; 
        Test.startTest();
        Boolean succcess = GeneratePDFController.attachVFPageAsPDF(quoteId, VFURL+quoteId, 'Quote', 'Test Description');
        Test.stopTest();

        List<ContentDocumentLink> files = [SELECT Id,
            ContentDocumentId, 
            ContentDocument.Title, 
            ContentDocument.LatestPublishedVersionId, 
            ContentDocument.FileType, 
            ContentDocument.ContentSize, 
            LinkedEntityId 
        FROM ContentDocumentLink 
        WHERE linkedEntityId = :quoteId];

        System.assertEquals(1, files.size());
        System.assert(succcess);
    }

    @isTest
    static void testPDFAttachmentMissingTitle(){
        Id quoteId = [SELECT Id FROM Quote LIMIT 1].Id; 
        Test.startTest();
        Boolean succcess = GeneratePDFController.attachVFPageAsPDF(quoteId, VFURL+quoteId, null,null);
        Test.stopTest();

        List<ContentDocumentLink> files = [SELECT Id,
            ContentDocumentId, 
            ContentDocument.Title, 
            ContentDocument.Description, 
            ContentDocument.FileType, 
            ContentDocument.ContentSize, 
            LinkedEntityId 
        FROM ContentDocumentLink 
        WHERE linkedEntityId = :quoteId];

        System.assertEquals(1, files.size());
        System.assertEquals(GeneratePDFController.DEFAULT_FILE_NAME, files[0].ContentDocument.Title);
        System.assertEquals(GeneratePDFController.DEFAULT_FILE_NAME, files[0].ContentDocument.Description);
        System.assert(succcess);
    }

    @isTest
    static void testPDFAttachmentMissingRecordIdAndVF(){
        Id quoteId = [SELECT Id FROM Quote LIMIT 1].Id; 
        Test.startTest();
        Boolean customExceptionCaught = false;
        try{
            GeneratePDFController.attachVFPageAsPDF(null, null, null,null);
        }catch(AuraHandledException e){
            customExceptionCaught = true;
        }
        Test.stopTest();

        List<ContentDocumentLink> files = [SELECT Id,
            ContentDocumentId, 
            ContentDocument.Title, 
            ContentDocument.LatestPublishedVersionId, 
            ContentDocument.FileType, 
            ContentDocument.ContentSize, 
            LinkedEntityId 
        FROM ContentDocumentLink 
        WHERE linkedEntityId = :quoteId];

        System.assertEquals(0, files.size());
        System.assert(customExceptionCaught);
    }
}
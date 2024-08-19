@IsTest
public with sharing class MobileFileUploadsTriggerHelper_Test {

    @isTest
    static void testGetMobFileQueryMap() {

        Mobile_File_Uploads__c file = new Mobile_File_Uploads__c();
            file.Upload_Complete__c = false;
        insert file;

        ContentVersion content = new ContentVersion(); 
            content.Title = 'Header_Picture1'; 
            content.PathOnClient = '/' + content.Title + '.jpg'; 
            Blob bodyBlob = Blob.valueOf('Unit Test ContentVersion Body'); 
            content.VersionData = bodyBlob; 
            content.origin = 'H';
        insert content;

        ContentDocumentLink contentlink = new ContentDocumentLink();
            contentlink.LinkedEntityId = file.id;
            contentlink.ContentDocumentId = [SELECT ContentDocumentId FROM contentversion WHERE id = :content.Id].ContentDocumentId;
            contentlink.ShareType = 'I';
            contentlink.Visibility = 'AllUsers'; 
        insert contentlink;

        file.Upload_Complete__c = true;
        update file;
    }
}
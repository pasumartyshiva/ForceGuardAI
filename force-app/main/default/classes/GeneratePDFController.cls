public with sharing class GeneratePDFController {
    @TestVisible
    static final String DEFAULT_FILE_NAME = 'Business Plan';

    @AuraEnabled
    public static Boolean attachVFPageAsPDF(Id recordToAttachId, String vfURL, String desiredFileName, String description) {
        if(recordToAttachId==null||vfURL==null){
            throw new AuraHandledException('Missing configuration parameters for generation.  Please contact an administrator.');
        }
        desiredFileName = desiredFileName == null ? DEFAULT_FILE_NAME : desiredFileName;
        description = description == null ? DEFAULT_FILE_NAME : description;
        
        Savepoint sp = Database.setSavepoint();
        try{
            List<ContentVersion> cvs = new List<ContentVersion>();
            PageReference selectedVFPage = new PageReference(vfURL); 
            
            Blob vfPDF = Test.isrunningTest() ? Blob.valueOf('Test Text') : selectedVFPage.getContentAsPDF();

            ContentVersion cv = new ContentVersion();
            cv.Title = desiredFileName;
            cv.PathOnClient = desiredFileName + '.pdf';
            cv.VersionData = vfPDF;
            cv.Description = description;
            cv.IsMajorVersion = true; 

            insert cv;

            cv = [SELECT Id, ContentDocumentId, Title
                    FROM ContentVersion 
                    WHERE Id = :cv.Id];
                
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.LinkedEntityId = recordToAttachId;
            cdl.ContentDocumentId = cv.ContentDocumentId;
            cdl.shareType = 'I'; 
            cdl.Visibility = 'AllUsers';
            
            insert cdl;
        }catch(Exception e){
            Database.rollback(sp);
            throw new AuraHandledException('Missing configuration parameters for generation.  Please contact an administrator.');
        }
        
        
        return true; 
    }
}
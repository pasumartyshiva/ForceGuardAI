public class CloneFileService {
        
    @InvocableMethod(label='Clone Task Files' description='Clone the source Task\'s files to the target Task.')
    public static void cloneTaskFiles(List<RequestObj> request){
        String sourceTaskId = request[0].SourceTaskId;
        String targetTaskId = request[0].TargetTaskId;
        
        List<String> errors = new List<String>();
        List<ContentVersion> newFiles = new List<ContentVersion>();
        List<ContentDocumentLink> newFileLinks = new List<ContentDocumentLink>();
        
        List<ContentDocumentLink> relatedFiles = [
            SELECT ContentDocument.Id, 
                    ContentDocument.LatestPublishedVersion.VersionData,
                    ContentDocument.LatestPublishedVersion.Description,
                    ContentDocument.LatestPublishedVersion.Title,
                    ContentDocument.LatestPublishedVersion.PathOnClient
                FROM ContentDocumentLink 
                WHERE LinkedEntityId = :sourceTaskId
        ];
        
        if(relatedFiles.size() > 0){
            for(ContentDocumentLink cdl : relatedFiles){
                ContentVersion newFile = new ContentVersion(
                    Title = cdl.ContentDocument.LatestPublishedVersion.Title, 
                    Description = cdl.ContentDocument.LatestPublishedVersion.Description,
                    VersionData = cdl.ContentDocument.LatestPublishedVersion.VersionData,
                    PathOnClient = cdl.ContentDocument.LatestPublishedVersion.PathOnClient
                );  
                
                newFiles.add(newFile);
            } 
            
            List<Database.SaveResult> fileSaveResult = Database.Insert(newFiles,false);
            errors.addAll(processSaveResults(fileSaveResult));

            List<ContentVersion> filesSuccessfullyInsertedWithCD = [SELECT 
                ContentDocument.Id
                FROM ContentVersion 
                WHERE Id IN :newFiles
            ]; 

            for(ContentVersion file : filesSuccessfullyInsertedWithCD){
                ContentDocumentLink newCdl = new ContentDocumentLink(
                    LinkedEntityId = targetTaskId,
                    ContentDocumentId = file.ContentDocumentId,
                    ShareType = 'V',
                    Visibility = 'AllUsers'
                );
                
                newFileLinks.add(newCdl);
            }
            
            List<Database.SaveResult> fileCDLSaveResult = Database.Insert(newFileLinks,false);
            errors.addAll(processSaveResults(fileCDLSaveResult));
            
            System.debug(LOGGINGLEVEL.ERROR,errors);
        }
    }

    private static List<String> processSaveResults(List<Database.SaveResult> saveResultList){
        List<String> errors = new List<String>();
        for(Database.SaveResult result : saveResultList){
            if (!result.isSuccess()){
                for(Database.Error err : result.getErrors()) {            
                    System.debug(err.getStatusCode() + ': ' + err.getMessage());
                    errors.add(err.getMessage());
                }
            }
        }
        return errors; 
    }
    
	public class RequestObj {
        @InvocableVariable(label='Source Task Id' description='source task id' required=true)
        public string SourceTaskId;
        @InvocableVariable(label='Target Task Id' description='Target task id' required=true)
        public string TargetTaskId;
    }
}
/*
* Class Name - ContentVersionHelper
* Description - Checking Files specific for Second Use and updating Second Use Enable variable on Account
* Author - Ramandeep Kaur.
* Created Date - 07/06/2024.
* */

public class ContentVersionHelper {
    
    public static void processFiles(List<ContentVersion> newfiles){
        Set<String> specificDocClass = new Set<String>{'EOrderEHR', 'EOrder', 'Sticker Order', 'ChartOrder', 'MedicalOrderForm', 'Medical Order', 'VA Purchase Order'};
        Set<Id> accProcessedSet = new Set<Id>();
        Account accToUpdate;
        List<Account> accToUpdateList = new List<Account>();
        String originalCaseId = '';
        String docClass = '';
        Map<Id, String> ConDocClassMap = new Map<Id, String>();
        
        for(ContentVersion conVer: newfiles){
            if(conVer.Document_Class__c != null && specificDocClass.contains(conVer.Document_Class__c)){
                ConDocClassMap.put(conVer.ContentDocumentId, conVer.Document_Class__c);
            }
        }
        
        if(!ConDocClassMap.isEmpty()){
            for(ContentDocumentLink conDocLink: [Select Id, LinkedEntityId, ContentDocumentId from ContentDocumentLink where ContentDocumentId IN :ConDocClassMap.keySet()]){
                if(String.valueOf(conDocLink.LinkedEntityId.getsobjecttype()) == 'Account' && !accProcessedSet.contains(conDocLink.LinkedEntityId)){
                    accToUpdate = new Account();
                    accToUpdate.Id = conDocLink.LinkedEntityId;
                    accToUpdate.Enable_Second_Use_Buttons__c = true;
                    accToUpdateList.add(accToUpdate);
                    accProcessedSet.add(conDocLink.LinkedEntityId);
                }
                
                if(String.valueOf(conDocLink.LinkedEntityId.getsobjecttype()) == 'Case' && originalCaseId == '' && ConDocClassMap.containsKey(conDocLink.ContentDocumentId)){
                    originalCaseId = conDocLink.LinkedEntityId;
                    docClass = ConDocClassMap.get(conDocLink.ContentDocumentId);
                }
            }
            
            if(accToUpdateList != null && !accToUpdateList.isEmpty()){
                try{
                    update accToUpdateList;
                }catch(Exception ex){
                    System.debug(ex);
                }               
            }
            
            if(originalCaseId != '' && docClass != ''){
                Map<String, Object> params = new Map<String, Object>();
                Case originalCaseRec = [Select Id, AccountId, Service_Type__c, Service_Start_Date__c, End_of_Use_Date__c from Case where Id = :originalCaseId];
                params.put('OriginalOrder', originalCaseRec);
                params.put('OriginalDocClass', docClass);
                Flow.Interview.Identify_Second_Use_based_on_Files suFlow = new Flow.Interview.Identify_Second_Use_based_on_Files(params);
                suFlow.start();
            }
        }
    }
}
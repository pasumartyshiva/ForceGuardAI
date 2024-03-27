/*
* Class Name - ContentDocumentLinkHelper
* Description - Updating Document_Uploaded_on_Parent__c field on the all the related child accounts based on the File 
* associated with the Parent Account Record.
* Author - Farkhad Jabarov.
* Created Date - 08/28/2023.
* */

public class ContentDocumentLinkHelper {
    
    public static void updateAccounts(List<ContentDocumentLink> newfiles){
        List<Account> childActs = new List<Account>(); 
        List<Account> childActList = new List<Account>(); 
        set<Id> actIds= new Set<Id>();
        Integer cnt;
        List<ContentDocumentLink> condocList = new List<ContentDocumentLink>();
        Map<Id, Integer> ConMap=new Map<Id,Integer>();
        for(ContentDocumentLink cdl:newfiles){
            actIds.add(cdl.LinkedEntityId);
        }
        if(!actIds.isEmpty()){
            for(Account acnts:[SELECT Id, Name,ParentId,Document_Uploaded_on_Parent__c FROM Account WHERE ParentId IN:actIds]){
                childActs.add(acnts);
            }
            List<Account> atRec=[SELECT Id,(SELECT Id FROM ContentDocumentLinks) FROM Account WHERE Id IN :actIds];
            for(Account at:atRec){
                Id mapkey=at.Id;
                cnt=at.ContentDocumentLinks==null ? 0:at.ContentDocumentLinks.size();
                ConMap.put(mapkey,cnt);
            }
        }
        if(!ConMap.isEmpty()){
            Integer finalCon;
            for(Account act:childActs){
                Id actId=act.ParentId;
                finalCon=(!ConMap.isEmpty() && ConMap.containsKey(actId))?ConMap.get(actId):0;
                if(finalCon>0){
                    act.Document_Uploaded_on_Parent__c='Yes';
                    childActList.add(act);
                }
                else{
                    act.Document_Uploaded_on_Parent__c='No';
                    childActList.add(act);
                }
            }
            if(!childActList.isEmpty()) update childActList;
        }
    }
    
    /*
* Method Name- updateCase
* Description- Updating Note_Creation_Date__c field on Case with current date when  note gets created related to that case.
* Author- Rakshit Kumar
* Created Date - 03/13/2024
*/
    
    public static void updateCase(List<ContentDocumentLink> newfiles){
        Map<Id,Id> conDocIdsVsCaseIds = new Map<Id,Id>();
        List<Case> casesToUpdateList = new List<Case>();
        Case CaseToUpdate;
        
        for(ContentDocumentLink cdl:newfiles){
            if(String.valueOf(cdl.LinkedEntityId.getsobjecttype()) == 'Case'){
                conDocIdsVsCaseIds.put(cdl.ContentDocumentId,cdl.LinkedEntityId);
            }
        }
        
        if(!conDocIdsVsCaseIds.isEmpty()){
            for(ContentNote note: [select Id, LatestPublishedVersion.ContentDocumentId from ContentNote Where LatestPublishedVersion.ContentDocumentId IN :conDocIdsVsCaseIds.keySet() order by CreatedDate]){
                if(conDocIdsVsCaseIds.containsKey(note.LatestPublishedVersion.ContentDocumentId)){
                    CaseToUpdate = new Case();
                    CaseToUpdate.Id = conDocIdsVsCaseIds.get(note.LatestPublishedVersion.ContentDocumentId);
                    CaseToUpdate.Note_Creation_Date__c = System.today();
                    casesToUpdateList.add(CaseToUpdate);
                }
            }
            
            if(casesToUpdateList != null && !casesToUpdateList.isEmpty()){
                try{
                    update casesToUpdateList;
                }catch(Exception ex){
                    System.debug(ex);
                }
                
            }
        }
    }
    
}
public class VerifyPECOSCtrl {
    @AuraEnabled
    public static String fetchAPIData(ID recordIdData){
        try{
            if(String.isNotBlank(recordIdData)){
                String sObjectName = recordIdData.getSObjectType().getDescribe().getName();
                String query='Select Id,';
                if(sObjectName.equalsIgnoreCase('Contact')){
                    query += 'NPI__c From Contact Where ID =:recordIdData AND NPI__c != null';
                }else if(sObjectName.equalsIgnoreCase('Case')){
                    query += 'NPI__c From Case Where ID =:recordIdData AND NPI__c != null';
                }
                //List<Contact> lstCon = [Select NPI__c from Contact Where ID =:recordIdData];
                List<sObject> lstSobject = Database.query(query);
                if(lstSobject != null && lstSobject.size()>0 ){
                    HttpRequest req = new HttpRequest();
                    Http http = new Http();
                    req.setMethod('GET');
                    String npiValue = sObjectName.equalsIgnoreCase('Case') ? String.valueOf(lstSobject[0].get('NPI__c')) : String.valueOf(lstSobject[0].get('NPI__c'));
                    req.setEndPoint('https://data.cms.gov/data-api/v1/dataset/3d7326b6-f5cc-49ba-967b-20c484af40ce/data?filter[NPI]='+npiValue+'&column=PECOS_ASCT_CNTL_ID');
                    HttpResponse res = http.send(req);
                    if(sObjectName.equalsIgnoreCase('Case')){
                                Case cRec=[SELECT Id,NPI__c,Prescribing_Physician__c,PECOS_PACID__c FROM Case WHERE Id=:recordIdData];
                                if(cRec!=null && cRec.Prescribing_Physician__c!=null){
                                    Contact ctRec=[SELECT Id,PECOS_Enrolled__c FROM Contact WHERE Id=:cRec.Prescribing_Physician__c];
                                    if(ctRec!=null && ctRec.PECOS_Enrolled__c){
                                        ctRec.PECOS_Enrolled__c=false;
                                        update ctRec;  
                                    }
                                }
                                if(cRec!=null && cRec.PECOS_PACID__c!=null){
                                    cRec.PECOS_PACID__c=null;
                                    update cRec;
                                }
                            }
                    if(res != null){
                        List<Object> results = (List<Object>) JSON.deserializeUntyped(res.getBody());
                        if(results != null && results.size()>0){
                        System.debug('results--'+results);
                            //Contact objCon = new Contact();
                            Schema.SObjectType objectsType = Schema.getGlobalDescribe().get(sObjectName);
                            SObject newsObjects = objectsType.newSObject();
                            newsObjects.put('Id' ,recordIdData);
                            newsObjects.put('Last_Check_Date__c' ,System.now());
                            newsObjects.put('PECOS_PACID__c' ,String.valueOf(((Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(results[0]))).get('PECOS_ASCT_CNTL_ID')));
                            update newsObjects;    
                            }
                             return 'Success';
                            }                   
                      return 'NPI is not valid';
                    
                }else{
                    return 'NPI is not available';
                }
            }
        }catch(Exception ex){
            return 'Something Went Wrong Please try Again';
        }
        return 'NPI is not available';
    }
}
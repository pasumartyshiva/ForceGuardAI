/**
Class Name   : DocGenCriteriaController
Date Created : 17-July-2024
Created By   : Ramandeep Kaur
Description  : This is the class used to get visibility criterias for Form Generation on an Order
**/

global  without sharing class DocGenCriteriaController implements Callable, Omnistudio.VlocityOpenInterface2 {
    
    public Object call(String action, Map<String, Object> args) {

        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');

        return invokeMethod(action, input, output, options);
    }
    
    public Boolean invokeMethod(String methodName, Map<String,Object> inputMap, Map<String,Object> outputMap, Map<String,Object> options){    
        
        try{
            if (methodName == 'getDocGenCriteria'){
                return getDocGenCriteria(inputMap, outputMap, options) ;
            }
        }Catch(Exception ex){
            return false;
        }          
        return false;           
    }
    
    public Boolean getDocGenCriteria(Map<String,Object> inputMap, Map<String,Object> outputMap, Map<String,Object> options){ 
        
        String caseId = (String)options.get('CaseId');
        String AuthReq = '';
        Boolean isIntakeUser = FeatureManagement.checkPermission('Dispensing');
        Boolean isFRSUser = FeatureManagement.checkPermission('FRS_Team');
        Boolean isVAUser = FeatureManagement.checkPermission('VA_Team');
        Boolean isOrderProcessing = FeatureManagement.checkPermission('Order_Processing');
        Map<String, Boolean> allowedFormMap = new Map<String, Boolean>();
        
        Case caseRec = [Select Id, Service_Type__c, Service_Start_Date__c, Most_Recent_Care_Auth__c, Most_Recent_Care_Auth__r.Authorization_Outcome_Decision__c, Authorization_Override__c, Account.Active_Primary_Member_Plan__r.CEM_Authorization_Requirement__c, 
                        Status, Account.Active_Primary_Member_Plan__r.Plan.PlanType, Account.Active_Primary_Member_Plan__r.MCT_Authorization_Requirement__c, Account.Active_Primary_Member_Plan__r.HST_Authorization_Requirement__c, 
                        Account.Active_Primary_Member_Plan__r.HFMS_Authorization_Requirement__c, Account.Active_Primary_Member_Plan__r.LV_Authorization_Requirement__c, Sent_to_Billing__c 
                        from Case where Id = :caseId];
        
        switch on caseRec.Service_Type__c {
           when 'LifeVest' {
               AuthReq = caseRec.Account.Active_Primary_Member_Plan__r.LV_Authorization_Requirement__c;
           }
           when 'MCT' {
               AuthReq = caseRec.Account.Active_Primary_Member_Plan__r.MCT_Authorization_Requirement__c;
           }
           when 'HST' {
               AuthReq = caseRec.Account.Active_Primary_Member_Plan__r.HST_Authorization_Requirement__c;
           }
           when 'CEM' {
               AuthReq = caseRec.Account.Active_Primary_Member_Plan__r.CEM_Authorization_Requirement__c;
           }
           when 'HFMS' {
               AuthReq = caseRec.Account.Active_Primary_Member_Plan__r.HFMS_Authorization_Requirement__c;
           }
           
        }
        
        if((isIntakeUser || isFRSUser || isVAUser) && caseRec.Service_Type__c == 'LifeVest' && caseRec.Service_Start_Date__c == NULL && (!String.isBlank(caseRec.Authorization_Override__c) || (!String.isBlank(caseRec.Most_Recent_Care_Auth__r.Authorization_Outcome_Decision__c) && caseRec.Most_Recent_Care_Auth__r.Authorization_Outcome_Decision__c.contains('Denied')))){
            allowedFormMap.put('isPAF', true);
        }
        
        if((isIntakeUser || isOrderProcessing) && caseRec.Service_Type__c == 'LifeVest' && caseRec.Status == 'Dispensing' && caseRec.Account.Active_Primary_Member_Plan__r.Plan.PlanType == 'Medicare'){
            allowedFormMap.put('isABN', true);
        }
        
        if((isIntakeUser || isFRSUser || isOrderProcessing) && (caseRec.Service_Type__c == 'LifeVest' || !caseRec.Sent_to_Billing__c) && (AuthReq != '' && AuthReq.startsWith('Auth'))){
            allowedFormMap.put('isAuthForm', true);
        }
        
        if(allowedFormMap != null && !allowedFormMap.isEmpty()){
            outputMap.put('FormsMap', allowedFormMap);
        }
        
        return false;
    }
}
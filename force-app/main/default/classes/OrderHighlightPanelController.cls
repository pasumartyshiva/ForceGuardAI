/**
Class Name   : OrderHighlightPanelController
Date Created : 09-Aug-2024
Created By   : Ramandeep Kaur
Description  : This is the class used to get visibility criterias for Order Highlights Panel fields
**/

global  without sharing class OrderHighlightPanelController implements Callable, Omnistudio.VlocityOpenInterface2 {
    
    public Object call(String action, Map<String, Object> args) {

        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');

        return invokeMethod(action, input, output, options);
    }
    
    public Boolean invokeMethod(String methodName, Map<String,Object> inputMap, Map<String,Object> outputMap, Map<String,Object> options){    
        
        try{
            if (methodName == 'getOrderFields'){
                return getOrderFields(inputMap, outputMap, options) ;
            }else if (methodName == 'autoDenialReview'){
                return autoDenialReview(inputMap, outputMap, options) ;
            }
        }Catch(Exception ex){
            return false;
        }          
        return false;           
    }
    
    public Boolean getOrderFields(Map<String,Object> inputMap, Map<String,Object> outputMap, Map<String,Object> options){ 
        
        String caseId = (String)options.get('CaseId');
        
        outputMap.put('isDispensingUser', FeatureManagement.checkPermission('Dispensing'));
        outputMap.put('isOrderProcessing', FeatureManagement.checkPermission('Order_Processing'));
        outputMap.put('isAuthUser', FeatureManagement.checkPermission('Authorization'));
        outputMap.put('isReOrderUser', FeatureManagement.checkPermission('ReOrder'));
        outputMap.put('isIntakeLeadership', FeatureManagement.checkPermission('Intake_Leadership'));
        
        Case caseRec = [Select Id, Service_Type__c, CaseNumber, Account.ZNumber__c, Account.Name, Territory__c, Region__c, Owner.Name, SubStatus__c, 
                        End_of_Use_Date__c, Specific_End_Of_Use_Reason__c, Prescribing_Physician__r.Name, Facility__r.Name, Account.LatestDownloadDateTime__c 
                        from Case where Id = :caseId];
        
        outputMap.put('OrderRec', caseRec);
        
        if(caseRec.Account.LatestDownloadDateTime__c != null){
            outputMap.put('LastDownloadDate', caseRec.Account.LatestDownloadDateTime__c.format());
        }
        
        if(caseRec.End_of_Use_Date__c != null){
            outputMap.put('EndOfUseDate', caseRec.End_of_Use_Date__c.format());
        }
        
        return false;
    }
    
    public boolean autoDenialReview(Map<String,Object> inputMap, Map<String,Object> outputMap, Map<String,Object> options){
        Map<String, Object> params = new Map<String, Object>();
        String caseId = (String)inputMap.get('CaseId');
        params.put('recordId', caseId);
        Flow.Interview.Dispensing_Check_Flow adrFlow = new Flow.Interview.Dispensing_Check_Flow(params);
        adrFlow.start();
        return true;
    }
}
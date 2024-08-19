/*
*********************************************************
Apex Class Name    : OutOfCompliancePatientsBatch
Created Date       : June 10, 2024
@description       : This Batch Apex updates existing Case related to patient if it exists or creates a new case with related Problem code.
                     This is scheduled to run daily at 5:00 a.m and 12:00 p.m.
@author            : Rakshit Kumar
*/
public class OutOfCompliancePatientsBatch implements Database.batchable<sObject>,Schedulable {
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'Select Id,Patient_Record_Id__c,SerialNumber__c,Service_Type__c,Case_Id__c,Compliance_Reason__c From Device_Compliance__c Where Status__c = \''+ 'New' +'\'';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Device_Compliance__c> deviceComplianceRecords){
        try{
        Set<Id> caseIds = new Set<Id>();
        List<Case> CcrsToUpdate = new List<Case>();
        List<Case> newCcrs = New List<Case>();
        Set<Id> newCcrPatientIds = new Set<Id>();
        Map<Id,List<Case>> patientIdToOrders = new Map<Id,List<Case>>();
        Set<Id> updatedCcrIds = new Set<Id>();
        Set<Id> successfulPatientIds = new Set<Id>();
        Set<Id> newCcrIds = new Set<Id>();
        list<Case> newSuccessCcrs = new List<Case>();
        Map<String,Device_Compliance__c> CaseIdToDeviceCompliances = new Map<String,Device_Compliance__c>();
        Map<String,Device_Compliance__c> patientIdToDeviceCompliances = new Map<String,Device_Compliance__c>();
        List<Problem_Code__c> problemCodes = new List<Problem_Code__c>();
        Id LifevestRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('LifeVest CCR').getRecordTypeId();
        Id CDxRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('CDx CCR').getRecordTypeId();
        Id LVOwnerId = [Select Id from group where type='queue' and name='LV Patient Outreach Team Queue']?.Id;
        Id CDxOwnerId = [Select Id from group where type='queue' and name='CDx Patient Outreach Team Queue']?.Id;
        CodeSet noDownloadCode = [Select Id,Name,CodeDescription,Code from CodeSet Where IsActive   = true and Name='Tech Courtesy Call - No Download'];
        CodeSet wearTimeCode = [Select Id,Name,CodeDescription,Code from CodeSet Where IsActive   = true and Name='Tech Courtesy Call - Wear Time'];
        for(Device_Compliance__c rec : deviceComplianceRecords){
            if(!String.isBlank(rec.Case_Id__c)){
                caseIds.add(rec.Case_Id__c);
                CaseIdToDeviceCompliances.put(rec.Case_Id__c,rec);
            }
            else{
                if(!String.isBlank(rec.Patient_Record_Id__c)){
                    newCcrPatientIds.add(rec.Patient_Record_Id__c);
                    patientIdToDeviceCompliances.put(rec.Patient_Record_Id__c,rec);
                    Case cs = new Case();
                    if(!String.isBlank(rec.Service_Type__c) && rec.Service_Type__c.contains('LV')){
                        cs.RecordTypeId = LifevestRecordTypeId;
                        cs.OwnerId = LVOwnerId;
                    }
                    if(!String.isBlank(rec.Service_Type__c) && rec.Service_Type__c.contains('CDx')){
                        cs.RecordTypeId = CDxRecordTypeId;
                        cs.OwnerId = CDxOwnerId;
                    }
                    cs.Origin='Device Data';
                    cs.AccountId = rec.Patient_Record_Id__c;
                    cs.Urgency__c = 'Normal | Non-critical service codes';
                    cs.Date_of_Occurrence__c= System.today();
                    newCcrs.add(cs);
                }
                else{
                    rec.Status__c = 'Failed';
                }
            }
        }
        for(Case cs : [Select Id from Case Where Id In: caseIds]){
            String complianceReason = CaseIdToDeviceCompliances.get(cs.Id).Compliance_Reason__c??'';
            cs.Comments  = 'Patient is still experiencing a ' +complianceReason + ' issue';
            CcrsToUpdate.add(cs);
        }
        
        for (Case cs : [Select Id,AccountId from Case Where RecordTypeName__c ='Order' And Isclosed=false And AccountId In:newCcrPatientIds]){
            if(!patientIdToOrders.containsKey(cs.AccountId)){
                patientIdToOrders.put(cs.AccountId,new list<Case>{cs});
            }
            else{
                patientIdToOrders.get(cs.AccountId).add(cs);
            }
        }
        for(Case ccr : newCcrs){
            if(patientIdToOrders.containskey(ccr.AccountId) && patientIdToOrders.get(ccr.AccountId).size()==1){
                ccr.Order_at_time_of_CCR__c = patientIdToOrders.get(ccr.AccountId)[0].Id;
            }
        }
        if(!CcrsToUpdate.isEmpty()){
            System.debug('CcrsToUpdate'+CcrsToUpdate);
            List<Database.SaveResult> updateResults = Database.update(CcrsToUpdate, false);
            for(Database.SaveResult sr : updateResults){
                if(sr.isSuccess()){
                    updatedCcrIds.add(sr.getId());
                }
            }
        }
        if(!newCcrs.isEmpty()){
            List<Database.SaveResult> insertResults = Database.insert(newCcrs, false);
            for(Database.SaveResult sr : insertResults){
                if(sr.isSuccess()){
                    newCcrIds.add(sr.getId());
                }
            }
            
        }
        for(Case cs : newCcrs){
            if(!String.isBlank(cs.Id)){
                Problem_Code__c  code = new Problem_Code__c ();
                code.Case__c  = cs.Id;
                String complianceReason = patientIdToDeviceCompliances.get(cs.AccountId).Compliance_Reason__c??'';
                if(complianceReason.contains('Wear')){
                    code.Code_Set__c = wearTimeCode.Id;
                    code.Name = wearTimeCode.Name;
                    code.Problem_Description__c = wearTimeCode.CodeDescription;
                    code.Problem_Code__c = wearTimeCode.Code;
                }
                if(complianceReason.contains('Download')){
                    code.Code_Set__c = noDownloadCode.Id;
                    code.Name = noDownloadCode.Name;
                    code.Problem_Description__c = noDownloadCode.CodeDescription;
                    code.Problem_Code__c = noDownloadCode.Code;
                }
                problemCodes.add(code);
            }
        }
        if(!problemCodes.isEmpty()){
            insert problemCodes;
        }
        for(Case cs : [Select id,AccountId from Case Where Id In:newCcrIds]){
            successfulPatientIds.add(cs.AccountId);
        }
        for(Device_Compliance__c rec : deviceComplianceRecords){
            if(!String.isBlank(rec.Case_Id__c) && updatedCcrIds.contains(rec.Case_Id__c)){
                rec.Status__c = 'Processed';
            }
            else if(!String.isBlank(rec.Patient_Record_Id__c) && successfulPatientIds.contains(rec.Patient_Record_Id__c)){
                rec.Status__c = 'Processed';
            }
            else{
                rec.Status__c = 'Failed';
            }
        }
        update deviceComplianceRecords;
        }catch(Exception ex){
            System.debug('error'+ ex);
        }
    }
    
    public void finish(Database.BatchableContext bc){
        
    }
    
    public void execute(SchedulableContext sc) {
        // Schedule batch for 5 AM
        /*OutOfCompliancePatientsBatch batch1 = new OutOfCompliancePatientsBatch();
        System.schedule('OutOfCompliancePatientsBatch at 5 AM', '0 0 5 * * ?', batch1);*/
        
        // Schedule batch for 12 PM
        /*OutOfCompliancePatientsBatch batch2 = new OutOfCompliancePatientsBatch();
        System.schedule('OutOfCompliancePatientsBatch at 12 PM', '0 0 12 * * ?', batch2);*/
    }
}
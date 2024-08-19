public class DeviceComplianceTriggerHandler {
    
    /*
* Method Name- updatePatientRecordId
* Description- update the Patient Record Id and Case Id fields on Device Compliance records based on specific criteria. 
* Author- Rakshit Kumar
* Created Date - 6/7/2024
*/
    public static void updatePatientRecordId(List<Device_Compliance__c > deviceComplianceRecords){
        List<String> assetSerialNumbers = new List<String>();
        Map<String,String> serialNumberToPatientIds = new Map<String,String>();
        Map<Id,Id> patientIdToCaseId = new Map<Id,Id>();
        for(Device_Compliance__c rec : deviceComplianceRecords){
            if(!String.isBlank(rec.SerialNumber__c )){
                assetSerialNumbers.add(rec.SerialNumber__c);
                rec.Status__c ='New';
            }
        }
        for(Asset asset : [Select Id,AccountId,Status,SerialNumber From Asset where Status In('Active','RMA Open') And SerialNumber In:assetSerialNumbers And AccountId !=NULL]){
            serialNumberToPatientIds.put(asset.SerialNumber,asset.AccountId);
        }
        List<Case> cases = [Select Id,AccountId  from Case 
                            Where RecordTypeName__c In('LifeVest CCR','CDx CCR') 
                            AND Isclosed = false 
                            AND AccountId In:serialNumberToPatientIds.values() 
                            And Id In (Select Case__c from Problem_Code__c Where Name Like 'Tech Courtesy Call%')];
        for (Case c : cases) {
            patientIdToCaseId.put(c.AccountId, c.Id);
        }
        for(Device_Compliance__c rec : deviceComplianceRecords){
            if(serialNumberToPatientIds.containsKey(rec.SerialNumber__c)){
                String patientId = serialNumberToPatientIds.get(rec.SerialNumber__c);
                rec.Patient_Record_Id__c = patientId;
                if(patientIdToCaseId.containsKey(patientId)){
                    rec.Case_Id__c = patientIdToCaseId.get(patientId);
                }
            }
        }
    }
}
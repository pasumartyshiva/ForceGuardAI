trigger DeviceComplianceTrigger on Device_Compliance__c (before insert) {
    
    if(trigger.isBefore && trigger.isInsert){
        DeviceComplianceTriggerHandler.updatePatientRecordId(trigger.new);
    }
}
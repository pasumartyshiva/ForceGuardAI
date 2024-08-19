trigger MobileFileUploadsTrigger on Mobile_File_Uploads__c (after update) {

    Boolean isBeforeInsert = Trigger.isBefore && Trigger.isInsert;
    Boolean isBeforeUpdate = Trigger.isBefore && Trigger.isUpdate;
    Boolean isAfterInsert = Trigger.isAfter && Trigger.isInsert;
    Boolean isAfterUpdate = Trigger.isAfter && Trigger.isUpdate;

    if (isAfterUpdate) {
        System.debug('TESTE');
        Map<Id, Mobile_File_Uploads__c> mobFileQueryMap = MobileFileUploadsTriggerHelper.getMobFileQueryMap(Trigger.newMap.keySet());
        MobileFileUploadsTriggerHelper.captureAndPublishChanges(Trigger.new, Trigger.oldMap, mobFileQueryMap);
    }
}
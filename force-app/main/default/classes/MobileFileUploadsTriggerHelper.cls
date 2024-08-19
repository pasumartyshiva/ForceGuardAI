public with sharing class MobileFileUploadsTriggerHelper {

    public static Map<Id, Mobile_File_Uploads__c> getMobFileQueryMap(Set<Id> recordIds) {
        return new Map<Id, Mobile_File_Uploads__c>(getMobFileQueryList(recordIds));
    }

    public static List<Mobile_File_Uploads__c> getMobFileQueryList(Set<Id> recordIds) {
        return [
            SELECT Id, OwnerId, IsDeleted, Name, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, LastActivityDate, LastViewedDate, LastReferencedDate, Work_Order__c, Order__c, Patient__c, Status__c, File_Extension__c, Document_Class__c, Content_Version_ID__c, Upload_Complete__c, Service_Type__c,
                (
                    SELECT Id, ContentDocument.Id, ContentDocument.Title,
                        ContentDocument.FileType, ContentDocument.ContentSize, ContentDocument.FileExtension,
                        ContentDocument.LatestPublishedVersionId
                    FROM ContentDocumentLinks
                )
            FROM Mobile_File_Uploads__c 
            WHERE Id IN :recordIds 
        ];
    }

    public static void captureAndPublishChanges(
        List<Mobile_File_Uploads__c> newMobFiles,
        Map<Id, Mobile_File_Uploads__c> oldMobFilesMap, 
        Map<Id, Mobile_File_Uploads__c> mobFileQueryMap
    ) {
        // List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
        List<Mobile_File_Uploads__c> mobFilesToPublish = new List<Mobile_File_Uploads__c>();

        for (Mobile_File_Uploads__c newMobFile : newMobFiles) {
            Mobile_File_Uploads__c oldMobFile = oldMobFilesMap.get(newMobFile.Id);

            // IF NOT CHANGED, CONTINUE
            if (oldMobFile.Upload_Complete__c == newMobFile.Upload_Complete__c) {
                continue;
            }
            // IF CHANGED AND IS FALSE, CONTINUE
            if (newMobFile.Upload_Complete__c == false) {
                continue;
            }

            mobFilesToPublish.add(newMobFile);
        }

        // Publish the custom events
        if (!mobFilesToPublish.isEmpty()) {
            captureAndPublishChangesOnUpdate('Mobile_File_Uploads__c', mobFilesToPublish, mobFileQueryMap);
        }
    }

    public static void captureAndPublishChangesOnUpdate(String objectName, List<Mobile_File_Uploads__c> newRecords, Map<Id, Mobile_File_Uploads__c> recordQueryMap) {
        try {
            Id integrationUserId = platformEventsTriggerHelper.getIntegegrationUserId();
            System.debug('TESTE 2');

            List<SalesforceUpdates__e> eventsToPublish          = new List<SalesforceUpdates__e>();
            Map<Id, Map<String, Object>> changedFieldsMap       = platformEventsTriggerHelper.getFields(objectName, newRecords);
            Map<Id, Map<String, Object>> externalFieldsMap      = platformEventsTriggerHelper.getExternalFields(objectName, newRecords);
            Map<Id, Map<String, Object>> lookupFieldsMap        = platformEventsTriggerHelper.getRelatedLookupFields(objectName, newRecords);
            Boolean recordTypeIdExists                          = checkIfObjectHasRecordType(objectName);
            System.debug('TESTE 3');

            System.debug('==newRecords==' + newRecords);

            Set<Id> userIds = new Set<Id>();
            for (Mobile_File_Uploads__c updatedRecord : newRecords) {
                userIds.add(updatedRecord.LastModifiedbyId);
            }

            Map<Id, User> userMap = new Map<Id, User>([
                SELECT Id, Name 
                FROM User 
                WHERE Id IN :userIds
            ]);

            for (Mobile_File_Uploads__c updatedRecord : newRecords) {
                Mobile_File_Uploads__c updatedQueryRecord          = recordQueryMap.get(updatedRecord.Id);
                Id recordUserModifiedId             = updatedRecord.LastModifiedbyId;
                Boolean isModifiedByIntegration     = (recordUserModifiedId == integrationUserId);
                User userRecord                     = userMap.get(recordUserModifiedId);
                List<ContentDocumentLink> contents  = updatedQueryRecord.ContentDocumentLinks;
                System.debug('==contents==' + contents);

                if(isModifiedByIntegration == false){
                    Map<String, Object> changedFields = changedFieldsMap.get(updatedRecord.Id);
                    Map<String, Object> externalFields = externalFieldsMap.get(updatedRecord.Id);
                    Map<String, Object> lookupFields = lookupFieldsMap.get(updatedRecord.Id);

                    changedFields.put('uploadedFiles', contents);

                    System.debug('==changedFields==' + changedFields);
                    System.debug('==externalFields==' + externalFields);
                    System.debug('==JSON.serialize(externalFields)==' + JSON.serialize(externalFields));

                    // If there are changes, create a CustomAccountChangeEvent and populate fields
                    if (!changedFields.isEmpty()) {

                        SalesforceUpdates__e  customEvent = new SalesforceUpdates__e();
                            customEvent.Object_Type__c              = objectName;
                            customEvent.Event_Type__c               = 'Update';
                            customEvent.RecordId__c                 = updatedRecord.Id;
                            customEvent.LastModifiedByID__c         = recordUserModifiedId.toString();
                            customEvent.Content_File_Metadata__c    = JSON.serialize(contents);
                            customEvent.LastModifiedByUser__c       = userRecord?.Name;
                            customEvent.RecordTypeId__c             = recordTypeIdExists ? (String) updatedRecord.get('RecordTypeId') : null;
                            customEvent.ChangedFields__c            = JSON.serialize(changedFields);
                            customEvent.External_Ids__c             = JSON.serialize(externalFields);
                            customEvent.RelatedRecordIds__c         = JSON.serialize(lookupFields);
                        eventsToPublish.add(customEvent);
                    }
                }
            }

            System.debug('==eventsToPublish=='+eventsToPublish);

            // Publish the custom events
            if (!eventsToPublish.isEmpty()) {
                EventBus.publish(eventsToPublish);
                
                ErrorLogger.logError('Events' ,'Trigger', 'MobileFileUploadsTriggerHelper' , 'captureAndPublishChangesOnUpdate','', JSON.serialize(eventsToPublish), null, null);
            }
        } catch (Exception err){
            //ErrorLogger.logError('Exception','Trigger', 'MobileFileUploadsTriggerHelper' , 'captureAndPublishChangesOnUpdate', '',null, e, null);
        }
    }

    public static Boolean checkIfObjectHasRecordType(String objectName) {
        for (Schema.SObjectField field : platformEventsTriggerHelper.getSchemaFieldInfo(objectName)) {
            String fieldName = String.valueOf(field);

            if(fieldName == 'RecordTypeId'){
                return true;
            }
        }
        return false;
    }

}
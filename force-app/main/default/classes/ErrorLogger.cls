public class ErrorLogger {

    public static void logError(String RecordType, String type, String EntityName, String EntityMethod, String message, String logEvents, Exception ex, string recordId) {
        Id exceptionRecordTypeId = SObjectType.Error_Log__c.getRecordTypeInfosByDeveloperName().get('Errors').getRecordTypeId();
		Id eventsRecordTypeId = SObjectType.Error_Log__c.getRecordTypeInfosByDeveloperName().get('PlatformEventLogs').getRecordTypeId();

        String RT,exmessage;
        if(RecordType =='Exception'){
            RT = exceptionRecordTypeId;
        }
        if(RecordType =='Events'){
             RT = eventsRecordTypeId;
        }
        if(ex!=null){
            exmessage = ex.getMessage() + '\n' + ex.getStackTraceString();
        }else{
            exmessage = '';
        }
        Error_Log__c errorLog = new Error_Log__c(
            RecordTypeId = RT,
            Type__c = type,
            Message__c = message,
            Entity_Name__c = EntityName,
            Entity_Method__c  = EntityMethod,
            StackTrace__c = exmessage,
            Event_Log__c = logEvents,
            RecordId__c = (recordId == null ? '' : recordId)
        );
        system.debug('==errorLog='+errorLog);
        insert errorLog;
    }
}
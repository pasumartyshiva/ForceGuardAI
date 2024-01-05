public class ErrorLogger {

    public static void logError(String type, String EntityName, String EntityMethod, String message, Exception ex, Id recordId) {
        Error_Log__c errorLog = new Error_Log__c(
            Type__c = type,
            Message__c = message,
            Entity_Name__c = EntityName,
            Entity_Method__c  = EntityMethod,
            StackTrace__c = ex.getMessage() + '\n' + ex.getStackTraceString(),
            RecordId__c = String.valueOf(recordId)
        );

        insert errorLog;
    }
}
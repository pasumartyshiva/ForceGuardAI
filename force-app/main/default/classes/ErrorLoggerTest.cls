@isTest
public class ErrorLoggerTest {

    @isTest
    static void testErrorLogging() {
        // Test Apex error logging
        try {
            // Simulate an exception in Apex code
            Integer result = 1 / 0;
        } catch (Exception e) {
            Test.startTest();
            ErrorLogger.logError('Exception','Class','ErrorLoggerTest','testErrorLogging', 'Error occurred in test method','', e, null);
            Test.stopTest();
        }

        // Validate that an error log record is created
        List<Error_Log__c> errorLogs = [SELECT Id FROM Error_Log__c WHERE Type__c = 'Class' LIMIT 1];
        System.assert(!errorLogs.isEmpty(), 'Error log record should be created for Apex Class error');
    }

}
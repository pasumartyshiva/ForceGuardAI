/**
 * @class          OrderHighlightPanelControllerTest
 * @description    Test Class for OrderHighlightPanelController
 */
 
@IsTest
private class OrderHighlightPanelControllerTest {
    @TestSetup
    private static void setupTestData() {
    
        Id patientRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Patient').getRecordTypeId();
        Id orderRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Order').getRecordTypeId();
        
        Account acc = new Account(FirstName = 'John', LastName = 'Smith', RecordTypeId = patientRecordTypeId, LatestDownloadDateTime__c = System.now());
        insert acc;
        
        Case cs = new Case(AccountId = acc.Id, Service_Type__c = 'LifeVest', End_of_Use_Date__c = System.today(), Origin = 'Sticker', RecordTypeId = orderRecordTypeId);    
        insert cs;   
    }
    
    @IsTest
    static void orderDetailsTest() {
        String caseId = [Select Id from Case LIMIT 1].Id;
        Map<String, Object> iMap = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> optionMap = new Map<String, Object>();
        optionMap.put('CaseId', (Object) caseId);
        
        Test.startTest();
            OrderHighlightPanelController chpc = new OrderHighlightPanelController();
            chpc.call('getOrderFields', optionMap);
            chpc.invokeMethod('getOrderFields', iMap, outMap, optionMap);
        	chpc.invokeMethod('autoDenialReview', iMap, outMap, optionMap);
        Test.stopTest();      
    }
}
@isTest
public class DisplayDeviceDataControllerTest {

    @testSetup static void setup() {
        Account acc= new Account();
        acc.Name = 'Test Patient';
        acc.ZNumber__c ='34567';
        insert acc;
    }
    // Test method for getBaselineData
    @isTest
    public static void testGetBaselineData() {
        Account patient = [Select Id,WCDNetUserNum__pc,ZNumber__c from Account];

        // Call the method under test
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        displayDeviceDataController.DeviceDownloadWrapper result = displayDeviceDataController.getBaselineData(
            '12345', 1234,patient.ZNumber__c ,String.valueOf(patient.Id));
        Test.stopTest();

        // Assert the result
        System.assertNotEquals(null, result, 'Result should not be null');
    }
    
    @isTest
    public static void testgetBaselineDeviceDownloadData(){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        displayDeviceDataController.getBaselineDeviceDownloadData(1234,'e4567');
        Test.stopTest();
    }
    
}
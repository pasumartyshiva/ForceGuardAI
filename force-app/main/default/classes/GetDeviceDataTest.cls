@IsTest
private class GetDeviceDataTest {
    private static final String ENCRYPTED_PARAMS = 'SOME_ENCRYPTED_PARAMS';

    @TestSetup
    private static void setupMethod() {
        Account acc = new Account(
            LastName = 'PatientName',
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Patient'),
            ZNumber__c = 'ZNUM1234'
        );
        insert acc;

        Asset device = new Asset(
            Name = 'Device',
            AccountId = acc.Id,
            SerialNumber = 'SERIALNUM1234'
        );
        insert device;

        Device_Download_Data__c data = new Device_Download_Data__c(
            Asset__c = device.Id
        );
        insert data;
    }

    @IsTest
    static void testBehaviour() {
        Account acc = [SELECT Id FROM Account];
        Device_Download_Data__c data = [SELECT Id FROM Device_Download_Data__c];

        Test.setMock(HttpCalloutMock.class, new MockResponse());
        Test.startTest();
        Assert.areEqual(GetDeviceData.PORTAL_BASE_URL + ENCRYPTED_PARAMS, GetDeviceData.getDevicePortalUrl(acc.Id));
        Assert.areEqual(GetDeviceData.DEVICE_BASE_URL + ENCRYPTED_PARAMS, GetDeviceData.getDeviceDataUrl(data.Id));
        Test.stopTest();
    }

    public class MockResponse implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            if (req.getEndpoint().containsIgnoreCase(LegacyDataCalloutService.BASELINE_PATH)) {
                LegacyDataCalloutService.BaseLineResponse baseLineResponse = new LegacyDataCalloutService.BaseLineResponse();
                baseLineResponse.wearId = 'WEAR1234';
                baseLineResponse.eventId = 'EVENT1234';
                res.setBody(JSON.serialize(new List<LegacyDataCalloutService.BaseLineResponse>{baseLineResponse}));
            } else {
                res.setBody(ENCRYPTED_PARAMS);
            }
            return res;
        }
    }
}
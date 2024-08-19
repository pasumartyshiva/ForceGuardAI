@isTest
public class MockHttpResponseGenerator implements HttpCalloutMock {
    // Implement this interface method
    public HTTPResponse respond(HTTPRequest req) {
        // Optionally, only send a mock response for a specific endpoint
        // and method.
        String body;
        if(req.getEndpoint().contains('PatientBaselineData')){
            body = '[{"patientInfo": {' +
                '"wearId": "ABC123",' +
                '"wcdPatientNumber":' +1234 +
                '}}]';
        }
        else if(req.getEndpoint().contains('BaselineDeviceDownloadData')){
            body = '{' +
                '"patientInfo": {' +
                    '"wearId": "string",' +
                        '"lastDownloadDate": "2024-06-06T17:23:02.544Z",' +
                            '"lastComplianceDate": "2024-06-06T17:23:02.544Z",'+
                                '"lastMonitorSerialNumber": "string"'+
                '}}';
        }
                // Create a fake response
                HttpResponse res = new HttpResponse();
                res.setHeader('Content-Type', 'application/json');
                res.setBody(body);
                res.setStatusCode(200);
                return res;
            }
        }
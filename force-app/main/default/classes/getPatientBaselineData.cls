public class getPatientBaselineData {
    public static void calloutData() {
        String endpoint = 'callout:PatientBaselineData';
        String payload = '{"monitorSerialNumber": "12345", "wcdPatientNumber":0 , "reimbursementPatientId": "", "salesforcePatientId": ""}';
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        request.setBody(payload);
        HttpResponse response = new Http().send(request);
        if (response.getStatusCode() == 200) {
            System.debug('Callout successful ' + response.getBody());
        } else {
            System.debug('Callout failed ' + response.getStatusCode());
            System.debug('Response: ' + response.getBody());
        }
    }
}
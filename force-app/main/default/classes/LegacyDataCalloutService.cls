public with sharing class LegacyDataCalloutService {
    public static final String ENCRYPT_PATH = '/cryptography/aes/encrypt';
    public static final String BASELINE_PATH = '/Baseline/Patient';

    public static String encryptData(String plainText) {
        return doCallout(ENCRYPT_PATH, '"' + plainText + '"');
    }

    public static List<BaseLineResponse> getPatientBaseline(String serialNum, Integer wcdNum, String zNum, Id sfPatientId) {
        String responseJson = doCallout(BASELINE_PATH, new BaseLineInputs(serialNum, wcdNum, zNum, sfPatientId).toJson());
        return (List<BaseLineResponse>)JSON.deserialize(responseJson, List<BaseLineResponse>.class);
    }

    private static String doCallout(String path, String body) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:LegacyDev' + path);
        req.setHeader('accept','text/plain');
        req.setHeader('Content-Type','application/json');
        req.setMethod('POST');
        req.setBody(body);

        HttpResponse res = new Http().send(req);
        System.debug('==rescode=='+res.getStatusCode());
        System.debug('==resbody=='+res.getBody());
        return res.getBody();
    }

    private class BaseLineInputs {
        private String monitorSerialNumber = '';
        private Integer wcdPatientNumber = 0;
        private String reimbursementPatientId = '';
        private String salesforcePatientId = '';

        public BaseLineInputs(String serialNum, Integer wcdNum, String zNum, Id sfPatientId) {
            if (!String.isBlank(serialNum)) monitorSerialNumber = serialNum;
            if (wcdNum != null) wcdPatientNumber = wcdNum;
            if (!String.isBlank(zNum)) reimbursementPatientId = zNum;
            if (sfPatientId != null) salesforcePatientId = sfPatientId;
        }

        public String toJson() {
            return JSON.serialize(this);
        }
    }

    public class BaseLineResponse {
        public String eventId;
        public String wearId;
    }
}
public with sharing class GetDeviceData {
    public static final String PORTAL_BASE_URL = 'https://devicedataportal-stage.zoll-lifevest.com/Home/PatientSearch/';
    public static final String DEVICE_BASE_URL = 'https://devicedataportal-stage.zoll-lifevest.com/ecgs/home/ecgplot?data=';

    @AuraEnabled
    public static String getDevicePortalUrl(Id accountId) {
        Asset device = [
            SELECT SerialNumber, Account.Id, Account.ZNumber__c, Account.LastName
            FROM Asset
            WHERE AccountId = :accountId
            LIMIT 1
        ];
        return PORTAL_BASE_URL + getEncryptedPortalParams('132755', 'joshuamccauley', device.Account, device.SerialNumber);
    }

    @AuraEnabled
    public static String getDeviceDataUrl(Id recordId) {
        Device_Download_Data__c deviceData = [
            SELECT Asset__r.SerialNumber, Asset__r.Account.ZNumber__c
            FROM Device_Download_Data__c
            WHERE Id = :recordId
        ];
        List<LegacyDataCalloutService.BaseLineResponse> responses = LegacyDataCalloutService.getPatientBaseline(
            deviceData.Asset__r.SerialNumber, null, deviceData.Asset__r.Account.ZNumber__c, null
        );
        if (!responses.isEmpty()) {
            return DEVICE_BASE_URL + getEncryptedDeviceDataParams('123837', 'egaffur', responses.get(0));
        }
        throw new GetDeviceDataException('Device not found');
    }

    private static String getEncryptedPortalParams(String userId, String userName, Account acc, String serialNumber) {
        String patientIdTypeAndId = acc.ZNumber__c != null
            ? '1|' + acc.ZNumber__c
            : '4|' + acc.LastName.toUpperCase();
        String encryptedParams = LegacyDataCalloutService.encryptData(
            userId + '|' + userName + '|' + patientIdTypeAndId + '|' + serialNumber + '|' + acc.Id
        );
        return EncodingUtil.urlEncode(encryptedParams, 'UTF-8');
    }

    private static String getEncryptedDeviceDataParams(String userId, String userName, LegacyDataCalloutService.BaseLineResponse response) {
        return LegacyDataCalloutService.encryptData(
            userId + '|' + userName + '|' + response.eventId + '|' + response.wearId
        );
    }

    public class GetDeviceDataException extends Exception {}
}
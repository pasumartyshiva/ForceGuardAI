@isTest
public class ExceptionsControllerTest {
    @isTest
    static void getExternalExceptionsUrlTest() {
        LVN_Lifecor_Settings__mdt LVNSettings = LVN_Lifecor_Settings__mdt.getInstance('Base');
        String profileName = [SELECT Name FROM Profile WHERE Id =: UserInfo.getProfileId() LIMIT 1].Name;

        ExceptionsController.User user = new ExceptionsController.User();
        user.Id = UserInfo.getUserId();
        user.Email = UserInfo.getUserEmail();
        user.Profile = profileName;
        user.FirstName = UserInfo.getFirstName();
        user.LastName = UserInfo.getLastName();

        ExceptionsController.Salesforce salesforce = new ExceptionsController.Salesforce();
        salesforce.SessionId =  UserInfo.getSessionId();

        ExceptionsController.RequestWrapper request = new ExceptionsController.RequestWrapper();
        request.User = user;
        request.Salesforce = salesforce;

        String testJSON = JSON.serialize(request);
        
        Blob salt = Blob.valueOf(ExceptionsController.STATIC_ENCRYPTION_SALT);
        Blob key = Blob.valueOf(LVNSettings.Key__c);
        Blob data = Blob.valueOf(testJSON);
        Blob encryptedSerializedJSON = Crypto.encrypt('AES256', key, salt, data);
        String encryptedSerializedJSONString = EncodingUtil.base64Encode(encryptedSerializedJSON);

        String urlEncodedJSON = EncodingUtil.urlEncode(encryptedSerializedJSONString+'&UserId='+UserInfo.getUserId(), 'UTF-8');
        
        String UrlExpected = LVNSettings.LVN_URL__c + '?request=' + urlEncodedJSON;
        
        Test.startTest();
        String Url = ExceptionsController.getExternalExceptionsUrl();
        Test.stopTest();

        System.assertEquals(Url, UrlExpected);
    }
}
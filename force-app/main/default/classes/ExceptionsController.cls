public with sharing class ExceptionsController {
    public static final String STATIC_ENCRYPTION_SALT = 'bGxvenBlbnJvZDIx';
    /* This method is used to return ExternalExceptionsUrl */
    @AuraEnabled(cacheable=true) 
    public static String getExternalExceptionsUrl(){
        LVN_Lifecor_Settings__mdt LVNSettings = LVN_Lifecor_Settings__mdt.getInstance('Base');

        if(LVNSettings==null){
            throw new AuraHandledException('LVN is not configured.  Please contact an administrator.');
        }

        String currentUserEmail = UserInfo.getUserEmail();
        List<Profile> Profile = [SELECT Name FROM Profile WHERE Id=:userinfo.getProfileId() LIMIT 1];
        String currentUserProfileName = Profile[0].Name;
        String currentUserFirstName = UserInfo.getFirstName();
        String currentUserLastName = UserInfo.getLastName();

        User user = new User();
        user.Id = UserInfo.getUserId();
        user.Email = currentUserEmail ;
        user.Profile = currentUserProfileName;
        user.FirstName = currentUserFirstName;
        user.LastName = currentUserLastName;

        Salesforce salesforce = new Salesforce();
        salesforce.SessionId =  UserInfo.getSessionId();

        RequestWrapper request = new RequestWrapper();
        request.User = user;
        request.Salesforce = salesforce;
        String SerializedJSON = JSON.serialize(request);
        
        Blob salt = Blob.valueOf(STATIC_ENCRYPTION_SALT); //yes, we're making this static
        Blob key = Blob.valueOf(LVNSettings.Key__c);
        //Blob key = EncodingUtil.base64Decode('3hR+E+ZDSzsoZw1W5cR3UKXmhJ/UZEcp4+Ulfh6x36Q=');
        Blob data = Blob.valueOf(SerializedJSON);
        //
        Blob encryptedSerializedJSON = Crypto.encrypt('AES256', key, salt, data);
        //Blob encryptedSerializedJSON = Crypto.encryptWithManagedIV('AES256', key, data);
        String encryptedSerializedJSONString = EncodingUtil.base64Encode(encryptedSerializedJSON);
        
        System.debug('encrypted string');
        System.debug(encryptedSerializedJSONString);
        
        String urlEncodedJSON = EncodingUtil.urlEncode(encryptedSerializedJSONString+'&UserId='+UserInfo.getUserId(), 'UTF-8');

        System.debug(urlEncodedJSON);

        String Url = LVNSettings.LVN_URL__c + '?request=' + urlEncodedJSON;
        return Url;
    }

    // Wrapper class for Storing User and Salesforce data 
    public class RequestWrapper {
        public User User { get; set; }
        public Salesforce Salesforce { get; set;}
    }

    // Wrapper class to store User details
    public class User{
        public Id Id { get; set;}
        public String Email { get; set;}
        public String Profile { get; set;}
        public String FirstName { get; set;}
        public String LastName { get; set;}
    }

    // Wrapper class to store Salesforce Id
    public class Salesforce{
        public String SessionId { get; set;}
    }

}
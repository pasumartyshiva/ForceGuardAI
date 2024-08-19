public with sharing class FacilityApiCalloutService {

    public class FacilityApiException extends Exception {}

    @AuraEnabled
    public static List<ApiFacility> queryFacilities(Map<String, String> parameters, String recordId){

        Set<String> allowedParams = new Set<String>{'name', 'street', 'zip', 'npi'};
        List<String> joinedParams = new List<String>();
        for (String allowedParam : allowedParams) {
            if (allowedParams.contains(allowedParam) == false) {
                continue;
            }

            String paramVal = parameters.get(allowedParam);
            if (paramVal != null && paramVal != '') {
                joinedParams.add(allowedParam+'='+EncodingUtil.urlEncode(paramVal, 'UTF-8'));
            }
        }

        String finalQuery = (joinedParams.size() > 0 ? '?'+String.join(joinedParams, '&') : '');
        System.debug(finalQuery);

        HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:FacilityApi'+finalQuery);
            req.setHeader('accept','text/plain');
            req.setHeader('Content-Type','application/json');
            req.setMethod('GET');
    
        HttpResponse res = new Http().send(req);

        if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
            System.debug('==rescode=='+res.getStatusCode());
            System.debug('==resbody=='+res.getBody());

            // String body = FacilityApiCalloutService_Mock.stdResponse();
            // String replacedBody = body.replaceAll('__c', '');
    
            String replacedBody = res.getBody().replaceAll('__c', '');
            List<ApiFacility> facilities = (List<ApiFacility>) JSON.deserialize(replacedBody, List<ApiFacility>.class);

            for (ApiFacility fac : facilities) {
                fac.RandomCode = generateRandomString(6);
                fac.ActionName = fac.SalesforceID?.length() > 0 ? (recordId != null ? 'Link Facility' : 'Open Facility') : 'Create Facility';
                fac.Facility_NPI_Link = fac.Facility_NPI != null ? 'https://npiregistry.cms.hhs.gov/provider-view/'+fac.Facility_NPI : '';
            }
    
            return facilities;
        } else {
            throw new FacilityApiException(res.getBody());
        }
    }

    private static String generateRandomString(Integer len) {
        final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
        String randStr = '';
        while (randStr.length() < len) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randStr += chars.substring(idx, idx+1);
        }
        return randStr; 
    }


    public class ApiFacility {
        @AuraEnabled public String ID {get;set;}
        @AuraEnabled public String Name {get;set;}
        @AuraEnabled public String BillingStreet {get;set;}
        @AuraEnabled public String BillingCity {get;set;}
        @AuraEnabled public String BillingStateCode {get;set;}
        @AuraEnabled public String BillingPostalCode {get;set;}
        @AuraEnabled public String BillingCountry {get;set;}
        @AuraEnabled public String Facility_Id {get;set;}
        @AuraEnabled public String Facility_NPI {get;set;}
        @AuraEnabled public String Facility_NPI_Link {get;set;}
        @AuraEnabled public String SalesforceID {get;set;}
        @AuraEnabled public String Definitive_FirmType {get;set;}
        @AuraEnabled public String Salesforce_ParentAccount_ID {get;set;}
        @AuraEnabled public String Salesforce_ParentAccount_Name {get;set;}
        @AuraEnabled public String ZOLL_FacilityName {get;set;}
        @AuraEnabled public String Definitive_ID {get;set;}
        @AuraEnabled public String Hospital_Id {get;set;}
        @AuraEnabled public String Network_Id {get;set;}
        @AuraEnabled public String Network_Parent_Id {get;set;}
        @AuraEnabled public String NPPES_LegalName {get;set;}
        @AuraEnabled public String NPPES_AlternateName {get;set;}
        @AuraEnabled public String NPPES_Primary_Taxonomy {get;set;}
        @AuraEnabled public String NPPES_AlternateTaxonomy {get;set;}
        @AuraEnabled public Decimal QualityScore {get;set;}

        // custom attributes for component functionality
        @AuraEnabled public String RandomCode {get;set;}
        @AuraEnabled public String ActionName {get;set;}
    }

}
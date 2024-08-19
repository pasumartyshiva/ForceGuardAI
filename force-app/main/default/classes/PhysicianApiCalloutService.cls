public with sharing class PhysicianApiCalloutService {

    public class PhysicianApiException extends Exception {}

    @AuraEnabled
    public static List<ApiPhysician> queryPhysicians(Map<String, String> parameters, String recordId, Boolean isFlow){

        Set<String> allowedParams = new Set<String>{'firstName', 'lastName', 'npi', 'streetAddress', 'city', 'zip'};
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
            // req.setEndpoint('callout:PhysicianApi?firstName=test');
            req.setEndpoint('callout:PhysicianApi'+finalQuery);
            req.setHeader('accept','text/plain');
            req.setHeader('Content-Type','application/json');
            req.setMethod('GET');

        HttpResponse res = new Http().send(req);
        System.debug('==rescode=='+res.getStatusCode());
        System.debug('==resbody=='+res.getBody());

        if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
            String replacedBody = res.getBody().replaceAll('__c', '');
            List<ApiPhysician> physicians = (List<ApiPhysician>) JSON.deserialize(replacedBody, List<ApiPhysician>.class);

            for (ApiPhysician phys : physicians) {
                phys.RandomCode = generateRandomString(6);
                phys.ActionName = 
                    (isFlow ? 'Select Physician' : phys.sfProviderRecordID?.length() > 0 ? (recordId != null ? 'Link Physician' : 'Open Physician') : 'Create Physician');
                phys.FacilityCount = phys.facilities?.size();
                phys.ShowFacilities = phys.facilities?.size() > 0;

                Integer facIndex = 0;
                for (ApiPhysicianFacility fac : phys.facilities) {
                    fac.FirstFacility = facIndex == 0;
                    facIndex++;
                }
            }
    
            return physicians;
        } else {
            throw new PhysicianApiException(res.getBody());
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


    public class ApiPhysician {
        @AuraEnabled public String firstName {get;set;}
        @AuraEnabled public String lastName {get;set;}
        @AuraEnabled public String npi {get;set;}
        @AuraEnabled public Boolean newProvider {get;set;}
        @AuraEnabled public String sfProviderRecordID {get;set;}
        @AuraEnabled public String sfContactID {get;set;}
        @AuraEnabled public Decimal qualityScore {get;set;}
        @AuraEnabled public List<ApiPhysicianFacility> facilities {get;set;}

        // custom attributes for component functionality
        @AuraEnabled public String RandomCode {get;set;}
        @AuraEnabled public String ActionName {get;set;}
        @AuraEnabled public Integer FacilityCount {get;set;}
        @AuraEnabled public Boolean ShowFacilities {get;set;}
    }

    public class ApiPhysicianFacility {
        @AuraEnabled public String sfFacilityRecordID {get;set;}
        @AuraEnabled public String facilityName {get;set;}
        @AuraEnabled public String phone {get;set;}
        @AuraEnabled public String fax {get;set;}
        @AuraEnabled public String facilityNPI {get;set;}
        @AuraEnabled public ApiPhysicianFacilityAddress address {get;set;}

        // custom attributes for component functionality
        @AuraEnabled public Boolean FirstFacility {get;set;}
    }

    public class ApiPhysicianFacilityAddress {
        @AuraEnabled public String city {get;set;}
        @AuraEnabled public String country {get;set;}
        @AuraEnabled public String countryCode {get;set;}
        @AuraEnabled public String postalCode {get;set;}
        @AuraEnabled public String state {get;set;}
        @AuraEnabled public String stateCode {get;set;}
        @AuraEnabled public String street {get;set;}
    }
}
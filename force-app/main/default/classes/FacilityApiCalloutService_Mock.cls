public class FacilityApiCalloutService_Mock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(stdResponse());
            res.setStatusCode(200);
        return res;
    }

    public static String stdResponse(){
        return '[{"ID":null,"Name":"TEST FACILITY","BillingStreet":null,"BillingCity":null,"BillingStateCode":null,"BillingPostalCode":null,"BillingCountry":null,"Facility_Id__c":null,"Facility_NPI__c":null,"SalesforceID":"0016w00000pB7csAAC","Definitive_FirmType":null,"Salesforce_ParentAccount_ID":"0016w00000pB7d7AAC","Salesforce_ParentAccount_Name":"PARENT TEST FACILITY","ZOLL_FacilityName__c":"TEST FACILITY","HospitalName":null,"Definitive_ID":0.0,"Hospital_Id__c":0.0,"Network_Id__c":0.0,"Network_Parent_Id__c":0.0,"NPPES_LegalName__c":null,"NPPES_AlternateName":null,"NPPES_Primary_Taxonomy":null,"NPPES_AlternateTaxonomy":null,"QualityScore":10.0,"SearchSource":"Salesforce"},{"ID":null,"Name":"FOOTHILLS SPORTS MEDICINE & REHABILITATION - OCOTILLO, LLC","BillingStreet":"19 VANREEN COTTAGES","BillingCity":"CHANDLER","BillingStateCode":"AZ","BillingPostalCode":"85248","BillingCountry":null,"Facility_Id__c":null,"Facility_NPI__c":"1316092117","SalesforceID":"0016w00000oFLZhAAO","Definitive_FirmType":null,"Salesforce_ParentAccount_ID":null,"Salesforce_ParentAccount_Name":null,"ZOLL_FacilityName__c":"FOOTHILLS SPORTS MEDICINE & REHABILITATION - OCOTILLO, LLC","HospitalName":null,"Definitive_ID":0.0,"Hospital_Id__c":0.0,"Network_Id__c":0.0,"Network_Parent_Id__c":0.0,"NPPES_LegalName__c":null,"NPPES_AlternateName":null,"NPPES_Primary_Taxonomy":null,"NPPES_AlternateTaxonomy":null,"QualityScore":10.0,"SearchSource":"Salesforce"}]';
    }
}
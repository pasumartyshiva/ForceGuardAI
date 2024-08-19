@isTest
public with sharing class FacilityApiCalloutService_Test {

    @isTest
    private static void testCalloutSuccess() {
        Test.setMock(HttpCalloutMock.class, new FacilityApiCalloutService_Mock());

        try {
            Test.startTest();
                List<FacilityApiCalloutService.ApiFacility> facilities = FacilityApiCalloutService.queryFacilities(new Map<String, String>{'name'=>'ABC'}, '123');

                List<FacilityApiCalloutService.ApiFacility> facilitiesParsed = (List<FacilityApiCalloutService.ApiFacility>) JSON.deserialize(FacilityApiCalloutService_Mock.stdResponse(), List<FacilityApiCalloutService.ApiFacility>.class);

            Test.stopTest();
        } catch (Exception ex) {
            System.assertEquals('FacilityApi callout error: 500', ex.getMessage());
        }
    }

    @isTest
    private static void testConstructor() {
        FacilityApiCalloutService.ApiFacility constFacility = new FacilityApiCalloutService.ApiFacility();
            constFacility.ID = null;
            constFacility.Name = 'TEST FACILITY';
            constFacility.BillingStreet = null;
            constFacility.BillingCity = null;
            constFacility.BillingStateCode = null;
            constFacility.BillingPostalCode = null;
            constFacility.BillingCountry = null;
            constFacility.Facility_Id = null;
            constFacility.Facility_NPI = null;
            constFacility.SalesforceID = '0016w00000pB7csAAC';
            constFacility.Definitive_FirmType = null;
            constFacility.Salesforce_ParentAccount_ID = '0016w00000pB7d7AAC';
            constFacility.Salesforce_ParentAccount_Name = 'PARENT TEST FACILITY';
            constFacility.ZOLL_FacilityName = 'TEST FACILITY';
            // constFacility.HospitalName = null;
            constFacility.Definitive_ID = '0.0';
            constFacility.Hospital_Id = '0.0';
            constFacility.Network_Id = '0.0';
            constFacility.Network_Parent_Id = '0.0';
            constFacility.NPPES_LegalName = null;
            constFacility.NPPES_AlternateName = null;
            constFacility.NPPES_Primary_Taxonomy = null;
            constFacility.NPPES_AlternateTaxonomy = null;
            constFacility.QualityScore = 10.0;
        // constFacility.SearchSource = 'Salesforce';
    }
}
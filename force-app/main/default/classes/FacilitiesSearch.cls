public with sharing class FacilitiesSearch {

    @AuraEnabled
    public static Case linkFacility(String facilityId, String caseId){
        Case caseToLink = new Case();
            caseToLink.Id = caseId;
            caseToLink.Facility__c = facilityId;
        update caseToLink;

        Case queriedCase = [SELECT Id, Prescribing_Physician__c FROM Case WHERE Id = :caseId];

        if (queriedCase.Prescribing_Physician__c != null) {
            HealthcarePractitionerFacility relation = new HealthcarePractitionerFacility();
                relation.AccountId = facilityId;
                relation.PractitionerId = queriedCase.Prescribing_Physician__c;
            insert relation;
        }

        return caseToLink;
    }

    @AuraEnabled
    public static Account createFacility(FacilityApiCalloutService.ApiFacility facilityData){
        Account newFacility = new Account();
            newFacility.RecordTypeId = Utils.getRecordTypeIdByDeveloperName('Account', 'Facility');
            newFacility.Name = facilityData.Name;
            newFacility.BillingStreet = facilityData.BillingStreet;
            newFacility.BillingCity = facilityData.BillingCity;
            newFacility.BillingStateCode = facilityData.BillingStateCode;
            newFacility.BillingPostalCode = facilityData.BillingPostalCode;
            newFacility.BillingCountry = facilityData.BillingCountry;
            newFacility.Facility_NPI__c = facilityData.Facility_NPI; //not writable
            newFacility.NPPES_Primary_Taxonomy__c = facilityData.NPPES_Primary_Taxonomy; //not writable
            newFacility.NPPES_AlternateTaxonomy__c = facilityData.NPPES_AlternateTaxonomy; //not writable
            newFacility.Firm_Type__c = facilityData.Definitive_FirmType;
            newFacility.Hospital_Id__c = facilityData.Hospital_Id;
            // newFacility.Network_Id__c = facilityData.Network_Id; //different types
            // newFacility.Network_Parent_Id__c = facilityData.Network_Parent_Id; //different types
            // newFacility.dhcsf__Definitive_ID__pc = facilityData.Definitive_ID;
            newFacility.NPPES_LegalName__c = facilityData.NPPES_LegalName;
            newFacility.NPPES_AlternateName__c = facilityData.NPPES_AlternateName;
            newFacility.ZOLL_FacilityName__c = facilityData.ZOLL_FacilityName;
        insert newFacility;

        return newFacility;
    }

    @AuraEnabled
    public static Case createAndLinkFacility(FacilityApiCalloutService.ApiFacility facilityData, String caseId){
        Account facility = createFacility(facilityData);
        return linkFacility(facility.Id, caseId);
    }
}

// Salesforce_ParentAccount_ID
// Salesforce_ParentAccount_Name
// QualityScore
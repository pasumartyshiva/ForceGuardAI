public with sharing class PhysicianSearch {

    @AuraEnabled
    public static Case linkPhysician(String physicianId, String caseId){
        Case caseToLink = new Case();
            caseToLink.Id = caseId;
            caseToLink.Prescribing_Physician__c = physicianId;
        update caseToLink;

        // Case queriedCase = [SELECT Id, Prescribing_Physician__c FROM Case WHERE Id = :caseId];

        // if (queriedCase.Prescribing_Physician__c != null) {
        //     HealthcarePractitionerFacility relation = new HealthcarePractitionerFacility();
        //         relation.AccountId = physicianId;
        //         relation.PractitionerId = queriedCase.Prescribing_Physician__c;
        //     insert relation;
        // }

        return caseToLink;
    }

    @AuraEnabled
    public static Contact createPhysician(PhysicianApiCalloutService.ApiPhysician physicianData){

        List<Account> standardHospitals = [SELECT Id FROM Account WHERE Name = 'Standard Hospital'];
        Account standardHospital = standardHospitals.size() > 0 ? standardHospitals.get(0) : new Account();

        if (standardHospital.Id == null) {
            standardHospital.Name = 'Standard Hospital';
            standardHospital.RecordTypeId = Utils.getRecordTypeIdByDeveloperName('Account', 'Hospital');
            insert standardHospital;
        }

        Contact newPhysycian = new Contact();
            newPhysycian.RecordTypeId = Utils.getRecordTypeIdByDeveloperName('Contact', 'Provider');
            newPhysycian.AccountId = standardHospital.Id;
            newPhysycian.FirstName = physicianData.firstName;
            newPhysycian.LastName = physicianData.lastName;
            newPhysycian.NPI__c = physicianData.npi;
        insert newPhysycian;

        return newPhysycian;
    }

    @AuraEnabled
    public static Case createAndLinkPhysician(PhysicianApiCalloutService.ApiPhysician physicianData, String caseId){
        Contact physician = createPhysician(physicianData);
        return linkPhysician(physician.Id, caseId);
    }

    public class FlowInput{
        @InvocableVariable public String physicianDataStr;
        @InvocableVariable public String caseId;
    }
    public class FlowOutput{
        @InvocableVariable public Case caseLinked;
    }

    @InvocableMethod(label='CreateAndLinkPhysicianString' description='Create and Link Physician to Case')
    public static List<FlowOutput> createAndLinkPhysicianString(List<FlowInput> inputs){
        List<FlowOutput> outs = new List<FlowOutput>();
        for (FlowInput input : inputs) {
            FlowOutput out = new FlowOutput();
            PhysicianApiCalloutService.ApiPhysician physicianData = (PhysicianApiCalloutService.ApiPhysician) JSON.deserialize(input.physicianDataStr, PhysicianApiCalloutService.ApiPhysician.class);

            if (physicianData.sfContactID != null && physicianData.sfContactID != '') {
                out.caseLinked = linkPhysician(physicianData.sfContactID, input.caseId);
                outs.add(out);
            } else {
                Contact physician = createPhysician(physicianData);
                out.caseLinked = linkPhysician(physician.Id, input.caseId);
                outs.add(out);
            }
        }
        return outs;
    }
}

// Salesforce_ParentAccount_ID
// Salesforce_ParentAccount_Name
// NPPES_Primary_Taxonomy
// NPPES_AlternateTaxonomy
// QualityScore
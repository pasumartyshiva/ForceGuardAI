public class caseWrapperClass {
    public String classname { get; set; }
    public String orderType { get; set; }
    public String reimbursementPatientID { get; set; }
    public String billingContactInfoPhoneNumberField { get; set; }
    //public String SalesforceCaseID{get;set;}
    public String SalesforceID{get;set;}
    public String SalesforceContactID{get;set;}
    public String brightreeIDField { get; set; }
    public String externalIDField { get; set; }
    public String firstField { get; set; }
    public String lastField { get; set; } 
    public String middleField { get; set; }
    public List<DiagnosisCode> diagnosisCodesField { get; set; }
    public String genderField { get; set; }
    public String heightField { get; set; }
    public Boolean infectiousConditionField { get; set; }
    public String accountGroupFieldIDField { get; set; }
    public String billingAddressFieldAddressLine1Field { get; set; }
    public String billingAddressFieldPostalCodeField { get; set; }
    public String billingAddressFieldStateField { get; set; }
    public String billingAddressFieldCityField { get; set; }
    public String deliveryAddressFieldAddressLine1Field { get; set; }
    public String deliveryAddressFieldCityField { get; set; }
    public String deliveryAddressFieldPostalCodeField { get; set; }
    public String deliveryAddressFieldStateField { get; set; }
    public String emergencyFieldFirstNameField { get; set; }
    public String emergencyFieldLastNameField { get; set; }
    public String birthDateField { get; set; }
    public String branchFieldIDField { get; set; }
    public String branchFieldValueField { get; set; }
    public String facilityFieldIDField { get; set; }
    public String facilityFieldValueField { get; set; }
    public String PatientFieldAccountGroupFieldIDField { get; set; }
    public String placeOfServiceFieldIDField { get; set; }
    public String ssnField { get; set; }
    public String employmentStatusField { get; set; }
    public String hardshipDiscountPctField { get; set; } 
    public Boolean isHardshipField { get; set; }
    public List<Payor> payorsField { get; set; }
    public OrderingDoctor orderingDoctor { get; set; }
    public SalesOrder salesOrder { get; set; }
    public String AuthRequired{get;set;}
    public class  DiagnosisCode{
        public String icdCode { get; set; }
        public String description { get; set; }
        public String diagType { get; set; }
        public Boolean selectedForUse { get; set; }
        public String sequence { get; set; }
    }
    public virtual class Payor {
        public String payorLevel { get; set; }
        public String payPercentField { get; set; }
        public String brightreeIDField { get; set; }
        public String deductibleField { get; set; }
        public String policyNumber { get; set; }
        public String groupNumber { get; set; }
        public String relationship { get; set; }
        public String startDate { get; set; }
        public String SubscriberFirstName { get; set; }
        public String SubscriberLastName { get; set; }
        public Boolean IncludeOnSO { get; set; }
        public Boolean AuthRequired { get; set; }
        public Date PAREffectiveDate { get; set; }
        public Date PARExpirationDate { get; set; }
        public String PARNumber { get; set; }
        public String PARDescriptionField { get; set; }
        public String MOStartDate { get; set; }
        public String LengthofNeed { get; set; }
        public String LengthofNeedUnits { get; set; }
        public String PrescribingPhysician { get; set; }
        public String RelationshipToSubscriber { get; set; }
        public Boolean LogPar { get; set; }
    }

    public class OrderingDoctor {
        public String firstField { get; set; }
        public String lastField { get; set; }
        public String middleField { get; set; }
        public String addressLine1Field { get; set; }
        public String addressLine2Field { get; set; }
        public String addressLine3Field { get; set; }
        public String cityField { get; set; }
        public String postalCodeField { get; set; }
        public String stateField { get; set; }
        public String npiField { get; set; }
        public Boolean pecosField { get; set; }
        public String phoneNumberField { get; set; }
        public String faxNumberField { get; set; }
    }

    public class SalesOrder {
        public String ScheduledDeliveryDateTimeField { get; set; }
        public String StopDateField { get; set; }
        public String StopReasonField { get; set; }
        public String SalesforceID{get;set;}
        public String SalesOrderClassificationFieldIDField { get; set; }
        public String facilityFieldIDField { get; set; }
        public String facilityFieldValueField { get; set; }
        public String branchFieldIDField { get; set; }
        public String branchFieldValueField { get; set; }
        public String placeOfServiceFieldIDField { get; set; }
        public String WIPStateKeyField { get; set; }
        public String OrderingDoctorFieldAddressLine1Field { get; set; }
        public String OrderingDoctorFieldCityField { get; set; }
        public String OrderingDoctorFieldPostalCodeField { get; set; }
        public String OrderingDoctorFieldStateField { get; set; }
        public String OrderingDoctorFieldNPIField { get; set; }
        public String OrderingDoctorFirstField { get; set; }
        public String OrderingDoctorLastField { get; set; }
        public List<DiagnosisCode> DiagnosisCodesField { get; set; }
        public String RenderingProviderFieldFacilityFieldIDField { get; set; }
        public String RenderingProviderFieldFacilityFieldValueField { get; set; }
        public Boolean CoverageVerifiedField { get; set; }
        public Boolean InsuranceVerifiedField { get; set; }
        //public List<Payor> PayorsField { get; set; }
        public Boolean eClaimsAttachmentField { get; set; }
        public String eClaimsAttachmentNumber { get; set; }
        public String eClaimsTransCodeField { get; set; }
        public String eClaimsTypeCodeField { get; set; }
        public List<SalesOrderItem> SalesOrderItemsField { get; set; }
        public String CustomFieldAuthOutcome { get; set; }
        public String CustomFieldZeroRevenue { get; set; }
        public String CustomFieldDowncodeReason { get; set; }
        public Boolean SalesOrderAutoConfirmInfoFieldAutoConfirmField { get; set; }
        public String externalIDField { get; set; }
    }

    public class SalesOrderItem {
        public String PriceTypeField { get; set; }
        public String QtyField { get; set; }
        public String ItemIdField { get; set; }
        public String PriceOptionFieldID { get; set; }
        public String ProcCodeField { get; set; }
        public boolean IsOffTheShelf{get;set;}
        public String lengthOfNeed{get;set;}
        public String lengthOfNeedUnits{get;set;}
        public String ServiceType{get;set;}
    }
    public class MedicareSheet{
        public String Payer{get;set;}
        public String CoversAt{get;set;}
        public String VerifiedVia{get;set;}
    }
    public class MedicaidSheet{
        public String Payer{get;set;}
        public Integer CoversAt{get;set;}
        public String Contact{get;set;}
        public Integer Reference{get;set;}
    }
    public class commercial{
        public String Payer{get;set;}
        public Integer InNetworkBenefits{get;set;}
        public Integer OutofNetworkBenefits{get;set;}
        public Integer CallRef{get;set;}
    }
    public class MedicareSupplement{
          public String Payer{get;set;}
        public Integer InNetworkBenefits{get;set;}
        public Integer OutofNetworkBenefits{get;set;}
        public Integer CallRef{get;set;}        
    }
    public class PatientPay{
        public String DoNotCreateaBenificationVerificationNote{get;set;}
               
    }
    public class MedicareReplacement{
          public String Payer{get;set;}
        public Integer InNetworkBenefits{get;set;}
        public Integer OutofNetworkBenefits{get;set;}
        public Integer CallRef{get;set;}         
    }
    public class HPA{
        public String UsedForPrisonPatientTo{get;set;}
        public String Payer{get;set;}
        public String PO{get;set;}
        public String EffectiveFrom{get;set;}
        public String EffectiveTo{get;set;}
        
    }
    public class VAMC{
        public String DonotSendForVAMC{get;set;}
    }
    
}
public class BTAccountOrder {

    public string dispensingDecision;
    public string reimbursementPatientID;
    public string brightreeIDField;
    public string externalIDField;
    public string firstField;
    public string lastField;
    public string middleField;
    public List<DiagnosisCodesField> diagnosisCodesField = new List<DiagnosisCodesField>();
    public Integer genderField;
    public string accountGroupFieldIDField = '3';
    public string billingAddressFieldAddressLine1Field;
    public string billingAddressFieldPostalCodeField;
    public string billingAddressFieldStateField;
    public string billingAddressFieldCityField;
    public string deliveryAddressFieldAddressLine1Field;
    public string deliveryAddressFieldCityField;
    public string deliveryAddressFieldPostalCodeField;
    public string deliveryAddressFieldStateField;
    public string emergencyFieldFirstNameField;
    public string emergencyFieldLastNameField;
    public Date birthDateField;
    public Integer branchFieldIDField = 101;
    public string branchFieldValueField = 'PITTSBURGH';
    public Integer facilityFieldIDField = 1;
    public string facilityFieldValueField = 'PITTSBURGH';
    public string patientFieldAccountGroupFieldIDField;
    public Integer placeOfServiceFieldIDField = 4;
    public string ssnField;
    public string hardshipDiscountPctField;
    public string isHardshipField;
    public List<PayorsField> payorsField = new List<PayorsField>();
    public OrderingDoctor orderingDoctor = new OrderingDoctor();
    public SalesOrder salesOrder = new SalesOrder();
    public String SalesforceID;
    public string SalesforceContactID;

    public class DiagnosisCodesField {
        public string icdCode;
        public string description;
        public Integer diagType = 2;
        public Boolean selectedForUse = true;
        public Integer sequence;
    }

    public class PayorsField {
        public string payorLevel = '0';
        public String payPercentField;
        public string brightreeIDField;
        public Decimal deductibleField;
        public string policyNumber;
        public string groupNumber;
        public string relationship = '1';
        public Date startDate;
        public string SubscriberFirstName;
        public string SubscriberLastName;
        public Boolean authRequired;
        public Boolean IncludeOnSo = true;
        public string PARNumber;
        public Date PAREffectiveDate;
        public string PARDescriptionField;
        public Boolean EligibilityVerified;
        public Datetime VerifiedDate;
        public string VerifiedMethod;
        public Integer AuthStatus;
        public String InsuranceType;
        public String PONumberField;
        public Date PARExpirationDate; 
        public Decimal DiscountPercentField;
    }

    public class OrderingDoctor{
        public string firstField;
        public string lastField;
        public string middleField;
        public string addressLine1Field;
        public string addressLine2Field;
        public string addressLine3Field;
        public string cityField;
        public string postalCodeField;
        public string stateField;
        public string npiField;
        public string pecosField;
        public string phoneNumberField;
        public string faxNumberField;
        public string salesforceContactID;
    }

    public class SalesOrder{
        public string scheduledDeliveryDateTimeField;
        public string stopDateField;
        public string stopReasonField;
        public Integer facilityFieldIDField = 1;
        public string facilityFieldValueField = 'PITTSBURGH';
        public Integer branchFieldIDField = 101;
        public string branchFieldValueField = 'PITTSBURGH';
        public Integer placeOfServiceFieldIDField = 4;
        public string wipStateKeyField;
        public string orderingDoctorFieldAddressLine1Field;
        public string orderingDoctorFieldCityField;
        public string orderingDoctorFieldPostalCodeField;
        public string orderingDoctorFieldStateField;
        public string orderingDoctorFieldNPIField;
        public string orderingDoctorFirstField;
        public string orderingDoctorLastField;
        public List<DiagnosisCodesField> diagnosisCodesField = new List<DiagnosisCodesField>();
        public Integer renderingProviderFieldFacilityFieldIDField = 1;
        public string renderingProviderFieldFacilityFieldValueField = 'PITTSBURGH';
        public Boolean coverageVerifiedField = false;
        public Boolean insuranceVerifiedField;
        public List<PayorsField> payorsField = new List<PayorsField>{};
        public string eClaimsAttachmentField;
        public List<SalesOrderItemsField> SalesOrderItemsField = new List<SalesOrderItemsField>{};
        public string customFieldAuthOutcome;
        public string customFieldZeroRevenue;
        public string customFieldDowncodeReason;
        public string salesOrderAutoConfirmInfoFieldAutoConfirmField;
        public string externalIDField;
        public Boolean KXReviewRequired;
        public Date CMNInitialDate;
        public Date CMNDoctorSignDate;
        public Integer CMNLengthNeeded;
        public Integer salesOrderClassificationFieldIDField;
        public String SalesforceID;
        public Integer HomeHostIpaTpa;
        public Date F2FExpirationDate;
        public Integer LOA = 1;
        public Boolean IncludeOnSo;
        public String RevRecIndicator;
        public Decimal DiscountPercentField;
    }

    public class SalesOrderItemsField {
        // public string priceTypeField;
        // public string qtyField;
        // public string itemIdField;
        // public string procCodeField;
        public String OptField;
    }

    public BTAccountOrder() {}
}
/**
 * BTAccountOrderBuilder class is responsible for constructing BTAccountOrder instances
 * based on provided information such as Account details, Health Conditions, Contact details,
 * and Order details.
 */
public class BTAccountOrderBuilder {
    private Account account;
    private List<HealthCondition> healthConditions;
    private ContactPointAddress contactPointAddressBilling;
    private ContactPointAddress contactPointAddressShipping;
    private ContactContactRelation contactContactRelation;
    private List<MemberPlan> memberPlans;
    private PurchaserPlan purchaserPlan;
    private List<CoverageBenefit> coverageBenefits;
    private Contact contact;
    private Order salesOrder;
    private CarePreAuth carePreAuth;
    private Case order;

    private Map<String, WIP_State_Mapping__mdt> wipMappings {get {
        Map<String, WIP_State_Mapping__mdt> mappings = new Map<String, WIP_State_Mapping__mdt>();
        for (WIP_State_Mapping__mdt mapping : WIP_State_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}

    /**
     * setAccount method sets the Account details for the BTAccountOrder.
     * 
     * @param account The Account details to be set.
     * @return The BTAccountOrderBuilder instance.
     */
    public BTAccountOrderBuilder setAccount(Account account) {
        this.account = account;
        return this;
    }
    /**
     * setHealthConditions method sets the Health Conditions for the BTAccountOrder.
     * 
     * @param healthConditions The Health Conditions to be set.
     * @return The BTAccountOrderBuilder instance.
     */
    public BTAccountOrderBuilder setHealthConditions(List<HealthCondition> healthConditions) {
        this.healthConditions = healthConditions;
        return this;
    }
    /**
     * setContactPointAddressBilling method sets the Billing Contact Point Address for the BTAccountOrder.
     * 
     * @param contactPointAddressBilling The Billing Contact Point Address to be set.
     * @return The BTAccountOrderBuilder instance.
     */
    public BTAccountOrderBuilder setContactPointAddressBilling(ContactPointAddress contactPointAddressBilling) {
        this.contactPointAddressBilling = contactPointAddressBilling;
        return this;
    }
    /**
     * setContactPointAddressShipping method sets the Shipping Contact Point Address for the BTAccountOrder.
     * 
     * @param contactPointAddressShipping The Shipping Contact Point Address to be set.
     * @return The BTAccountOrderBuilder instance.
     */
    public BTAccountOrderBuilder setContactPointAddressShipping(ContactPointAddress contactPointAddressShipping) {
        this.contactPointAddressShipping = contactPointAddressShipping;
        return this;
    }
    /**
     * setContactContactRelation method sets the Contact-Contact Relation for the BTAccountOrder.
     * 
     * @param contactContactRelation The Contact-Contact Relation to be set.
     * @return The BTAccountOrderBuilder instance.
     */
    public BTAccountOrderBuilder setContactContactRelation(ContactContactRelation contactContactRelation) {
        this.contactContactRelation = contactContactRelation;
        return this;
    }
    /**
     * setMemberPlans method sets the Member Plans for the BTAccountOrder.
     * 
     * @param memberPlans The Member Plans to be set.
     * @return The BTAccountOrderBuilder instance.
     */
    public BTAccountOrderBuilder setMemberPlans(List<memberPlan> memberPlans) {
        this.memberPlans = memberPlans;
        return this;
    }
    /**
     * setPurchaserPlans method sets the Purchaser Plans for the BTAccountOrder.
     * 
     * @param purchaserPlan The Purchaser Plan to be set.
     * @return The BTAccountOrderBuilder instance.
     */
    public BTAccountOrderBuilder setPurchaserPlans(PurchaserPlan purchaserPlan) {
        this.purchaserPlan = purchaserPlan;
        return this;
    }
    /**
     * setCoverageBenefits method sets the Coverage Benefits for the BTAccountOrder.
     * 
     * @param coverageBenefits The Coverage Benefits to be set.
     * @return The BTAccountOrderBuilder instance.
     */
    public BTAccountOrderBuilder setCoverageBenefits(List<CoverageBenefit> coverageBenefits) {
        this.coverageBenefits = coverageBenefits;
        return this;
    }
    /**
     * setContact method sets the Contact details for the BTAccountOrder.
     * 
     * @param contact The Contact details to be set.
     * @return The BTAccountOrderBuilder instance.
     */
    public BTAccountOrderBuilder setContact(Contact contact) {
        this.contact = contact;
        return this;
    }
    /**
     * setSalesOrder method sets the Sales Order details for the BTAccountOrder.
     * 
     * @param salesOrder The Sales Order details to be set.
     * @return The BTAccountOrderBuilder instance.
     */
    public BTAccountOrderBuilder setSalesOrder(Order salesOrder) {
        this.salesOrder = salesOrder;
        return this;
    }
    /**
     * setCarePreAuth method sets the Care Preauthorization details for the BTAccountOrder.
     * 
     * @param carePreAuth The Care Preauthorization details to be set.
     * @return The BTAccountOrderBuilder instance.
     */
    public BTAccountOrderBuilder setCarePreAuth(CarePreAuth carePreAuth) {
        this.carePreAuth = carePreAuth;
        return this;
    }
    /**
     * setCase method sets the case details for the BTAccountOrder.
     * 
     * @param order The order details to be set.
     * @return The BTAccountOrderBuilder instance.
     */
    public BTAccountOrderBuilder setCase(Case order) {
        this.order = order;
        return this;
    }

    /**
     * build method constructs and returns a BTAccountOrder instance based on the provided information.
     * 
     * @return The constructed BTAccountOrder instance.
     */
    public BTAccountOrder build() {
        BTAccountOrder btAccountOrder = new BTAccountOrder();

        if (account != null) {
            btAccountOrder.firstField = account.FirstName;
            btAccountOrder.lastField = account.LastName;
            btAccountOrder.middleField = account.MiddleName;
            btAccountOrder.birthDateField = account.PersonBirthdate;
            if (account.Sex__c != null) {
                btAccountOrder.genderField = Integer.valueOf(AccountMappings.genderLabelsToMappings.get(account.Sex__c)?.LV_Value__c); 
            }
            btAccountOrder.ssnField = account.SSN__c;
            // btAccountOrder.externalIDField = account.ZNumber__c;
            btAccountOrder.externalIDField = account.ZOLL_Patient_Id__c;
            btAccountOrder.reimbursementPatientID = account.PatmanPatientID__c;
            btAccountOrder.SalesforceID = account.Id;
            btAccountOrder.brightreeIDField = account.BrightreePTKeyLV__c;
        }
        if (carePreAuth != null) {
            btAccountOrder.salesOrder.customFieldAuthOutcome = carePreAuth.Reason_for_Denial_Withdrawal__c;
        }
        if (contact != null) {
            btAccountOrder.orderingDoctor.faxNumberField = contact.Fax;
            btAccountOrder.orderingDoctor.firstField = contact.FirstName;
            btAccountOrder.orderingDoctor.lastField = contact.LastName;
            btAccountOrder.orderingDoctor.cityField = contact.MailingCity;
            btAccountOrder.orderingDoctor.postalCodeField = contact.MailingPostalCode;
            btAccountOrder.orderingDoctor.stateField = contact.MailingState;
            btAccountOrder.orderingDoctor.addressLine1Field = contact.MailingStreet;
            btAccountOrder.orderingDoctor.middleField = contact.MiddleName;
            btAccountOrder.orderingDoctor.npiField = contact.NPI__c;
            btAccountOrder.orderingDoctor.phoneNumberField = contact.Phone;
            btAccountOrder.orderingDoctor.salesforceContactID = contact.Id;
            btAccountOrder.SalesforceContactID = contact.Id;

            btAccountOrder.salesOrder.OrderingDoctorFirstField = contact.FirstName;
            btAccountOrder.salesOrder.OrderingDoctorLastField = contact.LastName;
            btAccountOrder.salesOrder.OrderingDoctorFieldCityField = contact.MailingCity;
            btAccountOrder.salesOrder.OrderingDoctorFieldPostalCodeField = contact.MailingPostalCode;
            btAccountOrder.salesOrder.OrderingDoctorFieldStateField = contact.MailingState;
            btAccountOrder.salesOrder.OrderingDoctorFieldAddressLine1Field = contact.MailingStreet;
            btAccountOrder.salesOrder.OrderingDoctorFieldNPIField = contact.NPI__c;
        }
        if (contactContactRelation != null) {
            btAccountOrder.emergencyFieldFirstNameField = contactContactRelation.RelatedContact?.FirstName;
            btAccountOrder.emergencyFieldLastNameField = contactContactRelation.RelatedContact?.LastName;
        }
        if (contactPointAddressBilling != null) {
            btAccountOrder.billingAddressFieldCityField = contactPointAddressBilling.City;
            btAccountOrder.billingAddressFieldPostalCodeField = contactPointAddressBilling.PostalCode;
            btAccountOrder.billingAddressFieldStateField = contactPointAddressBilling.State;
            btAccountOrder.billingAddressFieldAddressLine1Field = contactPointAddressBilling.Street;
        }
        if (contactPointAddressShipping != null) {
            btAccountOrder.deliveryAddressFieldCityField = contactPointAddressShipping.City;
            btAccountOrder.deliveryAddressFieldPostalCodeField = contactPointAddressShipping.PostalCode;
            btAccountOrder.deliveryAddressFieldStateField = contactPointAddressShipping.State;
            btAccountOrder.deliveryAddressFieldAddressLine1Field = contactPointAddressShipping.Street;
        }

        if (memberPlans != null) {
            for (memberPlan memberPlan : memberPlans) {
                BTAccountOrder.PayorsField payorsField = new BTAccountOrder.PayorsField();
                // payorsField.deductibleField = 0;
                // for (CoverageBenefit coverageBenefit : coverageBenefits) {
                //     payorsField.deductibleField += coverageBenefit.IndividualInNetworkDeductibleLimit;
                // }
                payorsField.startDate = memberPlan.EffectiveFrom;
                payorsField.groupNumber = memberPlan.GroupNumber;
                payorsField.policyNumber = memberPlan.HCNMemberId__c;              
                payorsField.authRequired = order.Integration_Authorization_Required__c;
                payorsField.brightreeIDField = memberPlan.Plan?.Brightree_Payer_Id__c;
                payorsField.EligibilityVerified = memberPlan.VerificationStatus?.startsWith('Active');
                payorsField.VerifiedDate = memberPlan.VerificationDateTime__c;
                payorsField.VerifiedMethod = memberPlan.VerifiedVia__c;
                payorsField.PONumberField = memberPlan.PO_Number__c;
                payorsField.SubscriberFirstName = memberPlan.Subscriber_First_Name__c;
                payorsField.SubscriberLastName = memberPlan.Subscriber_Last_Name__c;

                payorsField.ParEffectiveDate = carePreAuth?.Start_Date_of_Authorization__c;
                payorsField.PARExpirationDate = carePreAuth?.End_Date_of_Authorization__c;

                payorsField.AuthStatus = carePreAuth?.Authorization_Outcome_Decision__c != null && 
                    CarePreauthMappings.authStatusLabelsToMappings.get(carePreAuth.Authorization_Outcome_Decision__c) != null ?
                    Integer.valueOf(CarePreauthMappings.authStatusLabelsToMappings.get(carePreAuth.Authorization_Outcome_Decision__c).LV_Value__c) : 0;

                Member_Plan_Coverage_Sheet_Type_Mapping__mdt coverageSheetMappings = String.isNotEmpty(memberPlan.Coverage_Sheet_Type__c) ? 
                    MemberPlanMappings.coverageSheetTypeLabelsToMappings.get(memberPlan.Coverage_Sheet_Type__c) : null;
                if (coverageSheetMappings != null) {
                    payorsField.InsuranceType = String.IsEmpty(memberPlan.Bill_To_Type__c) ? coverageSheetMappings.No_Billing_Type_Value__c :
                        memberPlan.Bill_To_Type__c == 'Home Host' ? coverageSheetMappings.Home_Host_Value__c :
                        new Set<String> {'IPA not at Risk','TPA','IPA at Risk'}.contains(memberPlan.Bill_To_Type__c) ? coverageSheetMappings.TPA_IPA_at_risk_IPA_not_at_risk_Value__c :
                        coverageSheetMappings.LV_Value__c;
                }

                if (memberPlan.PrimarySecondaryTertiary != null) {
                    payorsField.payorLevel = MemberPlanMappings.payorLevelLabelsToMappings.get(memberPlan.PrimarySecondaryTertiary)?.LV_Value__c;
                }
                if (memberPlan.RelationshipToSubscriber != null) {
                    payorsField.relationship = MemberPlanMappings.relationshipLabelsToMappings.get(memberPlan.RelationshipToSubscriber)?.LV_Value__c;
                }
                
                if (memberPlan.In_Network_Coinsurance_Percentage__c != null) {
                    payorsField.payPercentField = String.valueOf(memberPlan.In_Network_Coinsurance_Percentage__c);
                }  
                if (carePreAuth != null && payorsField.authRequired) {
                    payorsField.PARNumber = carePreAuth.Authorization_Reference_Number__c;
                    payorsField.PARDescriptionField = carePreAuth.Authorization_Outcome_Decision__c;
                }

                BTAccountOrder.PayorsField payorsField2;
                if (new Set<String> {'Home Host','TPA','IPA at Risk'}.contains(memberPlan.Bill_To_Type__c)) {
                    payorsField.IncludeOnSo = false;
                    payorsField2 = (BTAccountOrder.PayorsField)JSON.deserialize(JSON.serialize(payorsField), BTAccountOrder.PayorsField.class);
                    payorsField2.IncludeOnSo = true;
                    payorsField2.authRequired = order.Integration_Authorization_Required__c;
                    payorsField2.payorLevel = MemberPlanMappings.payorLevelLabelsToMappings.get('Secondary')?.LV_Value__c;
                    payorsField2.brightreeIDField = memberPlan.Bill_To__r?.BT_LV_Payer_Id__c;
                    btAccountOrder.payorsField.add(payorsField2);
                } 
                
                btAccountOrder.payorsField.add(payorsField);

                btAccountOrder.salesOrder.PayorsField.add(payorsField);
                btAccountOrder.salesOrder.kXReviewRequired = memberPlan.Plan?.Is_KX_Review_Required__c;
                btAccountOrder.salesOrder.coverageVerifiedField = true;
                btAccountOrder.salesOrder.LOA = String.isEmpty(memberPlan.LOA_Fully_Executed__c) ? 2 : 1;
                btAccountOrder.salesOrder.IncludeOnSo = payorsField.IncludeOnSo;
                btAccountOrder.salesOrder.HomeHostIpaTpa = memberPlan.Bill_To_Type__c != null ? 
                    Integer.valueOf(MemberPlanMappings.billToTypeLabelsToMappings.get(memberPlan.Bill_To_Type__c)?.LV_Value__c) : 
                    null;

                if (payorsField2 != null) {
                    btAccountOrder.salesOrder.PayorsField.add(payorsField2);
                }
            }
        }
        
        if (healthConditions != null) {
            for (HealthCondition healthCondition : healthConditions) {
                BTAccountOrder.DiagnosisCodesField diagnosisCodesField = new BTAccountOrder.DiagnosisCodesField();
                diagnosisCodesField.icdCode = healthCondition.Code_Set_Code__c;
                diagnosisCodesField.description = healthCondition.Code_Set__r?.CodeDescription;
                diagnosisCodesField.sequence = btAccountOrder.diagnosisCodesField.size() + 1;
    
                btAccountOrder.diagnosisCodesField.add(diagnosisCodesField);
                btAccountOrder.salesOrder.DiagnosisCodesField.add(diagnosisCodesField);
            }
        }

        if (order != null) {
            btAccountOrder.salesOrder.CMNInitialDate = order.MO_Start_Date__c;
            btAccountOrder.salesOrder.CMNDoctorSignDate = order.Date_the_Doctor_Signed__c;
            btAccountOrder.salesOrder.CMNLengthNeeded = order.Estimated_Length_Of_Need__c?.intValue();
            btAccountOrder.salesOrder.salesOrderClassificationFieldIDField = order.Second_Use__c ? 2 : 3;
            btAccountOrder.salesOrder.wipStateKeyField = wipMappings.get(order.WIP_State__c)?.Brightree_Value__c;
            btAccountOrder.salesOrder.externalIDField = order.Id;
            btAccountOrder.salesOrder.SalesforceID = order.Id;
            btAccountOrder.salesOrder.F2FExpirationDate = order.Date_of_Signed_Face_To_Face_Encounter__c?.addMonths(6).addDays(-1);
            
            btAccountOrder.dispensingDecision = order.Dispensing_Decision__c;

            List<String> departmenAndRRI = new List<String>();
            if (String.isNotEmpty(order.Department__c)) {
                departmenAndRRI.add(order.Department__c);
                if (String.isNotEmpty(order.RRI__c)) {
                    departmenAndRRI.add(order.RRI__c);
                }
                String mappingLabel = String.join(departmenAndRRI, ' - ');
                Case_RRI_Department_Mapping__mdt metadataRecord = CaseMappings.departmentAndRRILabelsToMappings.get(mappingLabel);
                btAccountOrder.salesOrder.RevRecIndicator = metadataRecord?.LV_Value__c;
            }

            BTAccountOrder.SalesOrderItemsField salesOrderItemsField = new BTAccountOrder.SalesOrderItemsField();
            salesOrderItemsField.OptField = order.Pricing_Option__c;
            btAccountOrder.salesOrder.SalesOrderItemsField.add(salesOrderItemsField);
        }

        return btAccountOrder;
    }
}
public class BrightreeBillingHelper {

    public List<caseWrapperClass> globalListWrapper = new List<caseWrapperClass>();
    public List<Case> newRecords                    = new List<Case>();
    public Map<Id, Case> oldRecordMap               = new Map<Id, Case>();

    public Map<Id, Case> caseQueryRecordMap         = new Map<Id, Case>();
    public Map<Id, Account> accountQueryRecordMap   = new Map<Id, Account>();

    // Initialize Ids
    public Set<Id> caseIds                  = new Set<Id>();
    public Set<Id> accountIds               = new Set<Id>();

    public Map<Id, List<ContactContactRelation>> mapContactRelation     = new Map<Id, List<ContactContactRelation>>();
    public Map<String, String> EnumRecords                              = new Map<String, String>();
    public Map<String, String> EnumRecords_MdtName                      = new Map<String, String>();
    public Map<Id, caseWrapperClass> mapCaseIdCaseWrapper               = new Map<Id, caseWrapperClass>();

    Map<String, BrightreeBillingHelperMapping__mdt> helperMappingVal    = null;

    public String globalEventType           = 'Send to Billing';
    public String globalEventClass          = 'BrightreeBillingHelper';

    public void BuildAndPublishSendToBilling(List<Case> var_newRecords, Map<Id, Case> var_oldRecordMap) {
        BuildSendToBilling(var_newRecords, var_oldRecordMap);
        PublishSendToBilling();

        // BrightreeBillingHelper BTHelperInit = new BrightreeBillingHelper();
        // BTHelperInit.BuildSendToBilling(var_newRecords, var_oldRecordMap);
        // BTHelperInit.PublishSendToBiling();
    }

    //   By FJ Refactored by JZ
    //   Refactored by JZ and ReRefactored by Luan
    public void BuildSendToBilling(List<Case> var_newRecords, Map<Id, Case> var_oldRecordMap) {
        try{
            System.debug('BuildSendToBilling IS BEING CALLED.');
            newRecords = var_newRecords;
            oldRecordMap = var_oldRecordMap;

            // List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();       

            InitializeCaseIds();

            caseQueryRecordMap = getCaseQueryRecordMap();
            accountQueryRecordMap = getAccountQueryRecordMap();

            InitialSetup();

            helperMappingVal = helperMapping();

            mapCaseIdCaseWrapper = new Map<Id, caseWrapperClass>();

            // map auth information
            for (Case caseRecord : newRecords) {
                Case oldCaseRecord = oldRecordMap.get(caseRecord.Id);
                Case caseQueryRecord = caseQueryRecordMap.get(caseRecord.Id);
                Account associatedCaseQueryAccount = accountQueryRecordMap.get(caseQueryRecord.AccountId);

                caseWrapperClass objWrapper = new caseWrapperClass();
                objWrapper.classname = 'BrightreeBillingHelper, but refactored.';

                // Initialize Address information
                CreateAddressInformation(objWrapper, associatedCaseQueryAccount);

                // Initialize Patient And service information
                CreatePatientAndServiceInformation(mapContactRelation, objWrapper, caseQueryRecord, associatedCaseQueryAccount);
                // objWrapper.infectiousConditionField=false;

                // Create Service and patient Information 

                // objWrapper.placeOfServiceFieldIDField='30';
                // objWrapper.employmentStatusField='0';

                // Create Referring Physician
                CreatePhysicianInformation(objWrapper, caseQueryRecord);

                // Create Account information
                CreateAccountInformation(objWrapper, caseQueryRecord);

                // Create Payor information
                CreatePayorInformation(objWrapper, caseQueryRecord, associatedCaseQueryAccount);

                // Diagnosis Code information 
                CreateDiagnosisCodes(objWrapper, caseQueryRecord);

                
                // Create main info on Sales order 
                caseWrapperClass.SalesOrder objsalesOrder = CreateSalesOrderInformation(caseRecord, caseQueryRecord, associatedCaseQueryAccount);
                objWrapper.salesOrder = objsalesOrder;

                List<caseWrapperClass.SalesOrderItem> salesOrderItemsList = CreateSalesOrderItems(caseRecord);
                objWrapper.salesOrder.SalesOrderItemsField = salesOrderItemsList;

                Task taskRecordFromFlow = createSendToBillingTask(caseRecord, oldCaseRecord);

                mapCaseIdCaseWrapper.put(caseRecord.Id, objWrapper);
            }

            // update map with new Tasks created from createSendToBillingTask internal Flow;
            caseQueryRecordMap = getCaseQueryRecordMap();

        } catch(exception e) {
            ErrorLogger.logError('Exception', 'Trigger', globalEventClass, 'BuildSendToBilling_error', '',null, e, null);
        }
    }

    public void PublishSendToBilling() {
        try{
            for(Id caseId : mapCaseIdCaseWrapper.keySet()) {
                caseWrapperClass objWrapper = mapCaseIdCaseWrapper.get(caseId);
                
                Case oldCaseRecord = oldRecordMap.get(caseId);
                Case caseQueryRecord = caseQueryRecordMap.get(caseId);
    
                // We want to initialize this lists in the for loop because if we dont we will have all cases in the list up until that point
                List<caseWrapperClass> listWrapper = new List<caseWrapperClass>();
    
                listWrapper.add(objWrapper);
                globalListWrapper.add(objWrapper);
    
                List<Task> relatedTasks = caseQueryRecord.Tasks == null ? new List<Task>() : caseQueryRecord.Tasks;
    
                // if (taskRecordFromFlow != null) {
                //     relatedTasks.add(taskRecordFromFlow);
                // }
    
                // Initialize Auth information
                Map<String, Object> mapStrVsObject = CreateAuthInformation(objWrapper, caseQueryRecord);
    
                SalesforceUpdates__e  customEvent = CreateCustomEvent(mapStrVsObject, listWrapper, caseQueryRecord, relatedTasks);
                // eventsToPublish.add(customEvent);
    
                PublishEvents(new List<SalesforceUpdates__e>{customEvent}, caseIds);
            }
        } catch(exception e) {
            ErrorLogger.logError('Exception','Trigger', globalEventClass , 'PublishSendToBiling_error', '',null, e, null);
        }
    }

    // Initialize Ids for accounts, phys, and case
    private void InitializeCaseIds() {
        for (Case caseRecord : newRecords) {
            caseIds.add(caseRecord.Id);
            // contactIds.add(caseRecord.Prescribing_Physician__c);
            accountIds.add(caseRecord.AccountId);
        }
    }

    // Initialize Ids for accounts, phys, and case
    private Map<Id, Case> getCaseQueryRecordMap() {
        return new Map<Id, Case>(getCaseList(caseIds));
    }
    

    public static List<Case> getCaseList(Set<Id> localCaseIds) {
        return [
            SELECT Id, CaseNumber, ContactId, Department__c, AuthorizationRequired__c, AccountId, Service_Type__c,
                WIP_Status__c, Downcode_Reason__c, WIP_State__c, LastModifiedbyId, PECOS_PACID__c, RRI__c,
                RecordTypeName__c, Authorization_Expiration_Date__c, AuthorizationStatus__c, Dispensing_Decision__c,
                Off_the_Shelf__c, Estimated_Length_Of_Need__c, Estimated_Length_Of_Need_Units__c, MO_Start_Date__c, Integration_Authorization_Required__c, Service_Start_Date__c,

                // CASE ACCOUNT FIELDS
                Account.Id, Account.FirstName, Account.MiddleName, Account.LastName, Account.PersonBirthdate,
                Account.Payer_Status__c, Account.BrightreePTKey__c, Account.FRS_Plan__c, Account.ZNumber__c,
                Account.SNumber__c, Account.MNumber__c, Account.HNumber__c, Account.PersonContactId,
                Account.WorkstationPatientID__c, Account.Phone, Account.FRS_Plan__r.In_Network_Pay_Percentage__c,
                Account.FRS_Plan__r.BT_Id__c, Account.Sex__c, Account.FRS_Plan__r.Auth_Req_d__c,
                Account.FRS_Plan__r.Brightree_Payer_Id__c, Account.FRS_Plan__r.Brightree_Payer_Id_CDx__c,
                Account.ZOLL_Patient_Id__c,

                // PHYSICIAN FIELDS
                Prescribing_Physician__r.Id, Prescribing_Physician__r.FirstName, Prescribing_Physician__r.MiddleName,
                Prescribing_Physician__r.LastName, Prescribing_Physician__r.MailingAddress, Prescribing_Physician__r.MailingStreet,
                Prescribing_Physician__r.MailingCountry, Prescribing_Physician__r.MailingCity, Prescribing_Physician__r.MailingPostalCode,
                Prescribing_Physician__r.MailingStateCode, Prescribing_Physician__r.MailingState, Prescribing_Physician__r.NPI__c,
                Prescribing_Physician__r.Phone, Prescribing_Physician__r.Fax, Prescribing_Physician__r.Name,

                (
                    SELECT Id, LastModifiedDate, Task_Detail_Link__c, WhatId, AccountId, WhatCount, Assigned_To__c,
                        Activity_Owner__c, Brightree_Notes_Jn__c, IsHighPriority, IsClosed, WhoCount, OwnerId, CreatedById,
                        RecordTypeId, FSL__Count_of_Events__c, AMS_Value_Deck__c, IsReminderSet, CoPA_Button_Visibility__c,
                        State__c, Status, IsDeleted, FSL__Count_of_Tasks__c, WhoId, Created_Date_2__c, IsVisibleInSelfService,
                        Priority, HealthCloudGA__TaskType__c, Territory_Manager__c, IsRecurrence, Primary_Activity__c,
                        Target_Type__c, Subject, SystemModstamp, Territory_Code__c, IsArchived, HFMS_Value_Deck__c, Type,
                        Submit_for_Approval__c, Task_Subject__c, TaskSubtype, Running_User__c, CreatedDate, LastModifiedById,
                        BrightreeNoteKey__c, Account.BrightreePTKey__c, Account.BrightreePTKeyLV__c, Description
                    FROM Tasks
                ),(
                    SELECT Id, Reason_for_Denial_Withdrawal__c, Order__c, Start_Date_of_Authorization__c , End_Date_of_Authorization__c,
                        Authorization_Reference_Number__c, Authorization_Outcome_Decision__c
                    FROM Care_Preauths__r 
                ),(
                    SELECT Id, Order__c, Code_Set_Code__c, HealthCondition.Code_Set__r.Name, HealthCondition.Code_Set__r.CodeDescription 
                    FROM HealthConditions__r 
                ),(
                    SELECT 
                        Id, Name, Category__c, Content_suite_ID__c, File_Extension__c, Patient__c, 
                        Order__r.Service_Type__c, 
                        Patient__r.BrightreePTKeyLV__c, Patient__r.BrightreePTKey__c, Patient__r.ZOLL_Patient_Id__c
                    FROM Content_Suite_Documents__r
                )
            FROM Case 
            WHERE Id IN :localCaseIds 
        ];
    }

    // Initialize Ids for accounts, phys, and case
    private Map<Id, Account> getAccountQueryRecordMap() {
        return new Map<Id, Account>([
            SELECT Id, Name,
                ( 
                    SELECT 
                        Id, MemberId, PrimarySecondaryTertiary, HCNMemberId__c, GroupNumber, RelationshipToSubscriber, EffectiveFrom, Subscriber_First_Name__c, Subscriber_Last_Name__c, Subscriber_Name__c, Coverage_Sheet_Type__c, Status, In_Network_Coinsurance_Percentage__c, Plan.Brightree_Payer_Id_CDx__c, Plan.Brightree_Payer_Id__c, Plan.Auth_Req_d__c, In_Network_Deductible_Limit__c
                    FROM MemberPlans 
                    WHERE Status = 'Active'
                ),
                ( 
                    SELECT Id, Address, IsPrimary, ParentId, AddressType, IsDefault
                    FROM ContactPointAddresses 
                    WHERE IsDefault = true 
                )
            FROM Account 
            WHERE Id IN :accountIds 
        ]);
    }

    // Initializing Data structures for use in function later
    private void InitialSetup() {

        //Enum Records
        for(Enum_Metadata__mdt enumValues : BrightreeBillingHelper_Utils.getEnumMetadataRecords()) {
            EnumRecords.put(enumValues.Salesforce_Key__c, enumValues.Enum_Value__c);

            String fullKey = (enumValues.Mapping_Field__c+' '+enumValues.Salesforce_Key__c).toUpperCase().replaceAll(' ', '_');
            System.debug(fullKey);
            EnumRecords_MdtName.put(fullKey, enumValues.Enum_Value__c);
        }
        
        // Account Member Plan map
        // for(MemberPlan objMP: [
        //     SELECT Id, MemberId, PrimarySecondaryTertiary, HCNMemberId__c, GroupNumber, RelationshipToSubscriber, EffectiveFrom, Subscriber_Name__c,Coverage_Sheet_Type__c, Status, Plan.In_Network_Pay_Percentage__c,Plan.Brightree_Payer_Id_CDx__c,Plan.Brightree_Payer_Id__c,Plan.Auth_Req_d__c
        //     FROM Memberplan 
        //     WHERE MemberId IN :accountIds AND Status = 'Active'
        // ]){
        //     if(objMP!=null) {
        //         if(!mapAccountMemberPlan.containsKey(objMP.MemberId)) {
        //             mapAccountMemberPlan.put(objMP.MemberId, new List<MemberPlan>());
        //         } 
        //         mapAccountMemberPlan.get(objMP.MemberId).add(objMP);
        //     }
        // } 
        
        // for(ContactPointAddress cca: [SELECT Id, Address, IsPrimary, ParentId, AddressType, IsDefault
        //     FROM ContactPointAddress WHERE ParentId IN :accountIds AND IsDefault = true ])
        // {
        //     if(cca!=null)
        //     {
        //         System.debug('cca--'+cca);
        //         if(!mapAccountAddress.containsKey(cca.ParentId))
        //         {
        //             mapAccountAddress.put(cca.ParentId,new List<ContactPointAddress>());
        //         } 
        //         mapAccountAddress.get(cca.ParentId).add(cca);
        //     }
        // }

        // Contact Relation Map
        List<ContactContactRelation> contactContactRelations = [
            SELECT Id, RelatedContactId, RelatedContact.FirstName, RelatedContact.LastName, Emergency_Contact__c
            FROM ContactContactRelation 
            WHERE Emergency_Contact__c = true 
            LIMIT 1
        ];
        for(ContactContactRelation ccr : contactContactRelations) {
            if(!mapContactRelation.containsKey(ccr.RelatedContactId)) {
                mapContactRelation.put(ccr.RelatedContactId, new List<ContactContactRelation>());
            }
            mapContactRelation.get(ccr.RelatedContactId).add(ccr);
       } 
    }
    
    // public void InitializeOrders() {
    //     for(Id caseId : caseQueryRecordMap.keySet()) {
    //         Case caseQueryRecord = caseQueryRecordMap.get(caseId);

    //         for (Order orderRecord : caseQueryRecord.Sales_Orders__r) {
    //             List<Order> orderList = mapOrders.get(orderRecord.Order__c);
    //             orderList = orderList == null ? new List<Order>() : orderList;
    //             orderList.add(orderRecord);
    //             mapOrders.put(orderRecord.Order__c, orderList);
    //             mapOrdersId.put(orderRecord.Id, orderList);

    //             // if (!mapOrders.containsKey(orderRecord.Order__c)) {
    //             //     mapOrders.put(orderRecord.Order__c, new List<Order>());
    //             //     mapOrdersId.put(orderRecord.Id, new List<Order>());
    //             // }
    //             // mapOrders.get(orderRecord.Order__c).add(orderRecord);
    //         }
    //     }
    // }

    // public static Map<Id, List<HealthCondition>> InitializeDiagnosisCodes()
    // {
    //     Map<Id, List<HealthCondition>> mapCareDiagnosis = new Map<Id, List<HealthCondition>>();
    //     for(HealthCondition chRec : [SELECT Id,Order__c,Code_Set_Code__c,HealthCondition.Code_Set__r.Name,HealthCondition.Code_Set__r.CodeDescription 
    //     FROM HealthCondition WHERE Order__c IN :caseIds]) {
    //         if(chRec == null) {
    //             continue;
    //         }

    //         System.debug('chRec--'+chRec);
    //         if (!mapCareDiagnosis.containsKey(chRec.Order__c)) 
    //         {
    //             mapCareDiagnosis.put(chRec.Order__c, new List<HealthCondition>());
    //             System.debug('mapCareDiagnosis--'+mapCareDiagnosis);
    //         }
    //         mapCareDiagnosis.get(chRec.Order__c).add(chRec);
    //     }
    //     return mapCareDiagnosis;
    // }

    // public static Map<Id, List<Contact>> InitializeContactMap(Set<Id> contactIds) {
    //     Map<Id, List<Contact>> mapContact = new Map<Id, List<Contact>>();

    //     // Initialize Contact 
    //     for(Contact ct:[SELECT Id,FirstName,MiddleName,LastName,MailingAddress,MailingStreet,MailingCountry,MailingCity,MailingPostalCode,MailingStateCode,
    //     MailingState,NPI__c,Phone,Fax FROM Contact WHERE Id=:contactIds limit 1])
    //     {
    //         if(ct!=null)
    //         {
    //             System.debug('ct--'+ct);
    //             if (!mapContact.containsKey(ct.Id)) {
    //                 mapContact.put(ct.Id, new List<Contact>());
    //             }
    //             mapContact.get(ct.Id).add(ct);
    //         }
    //     }
    //     return mapContact;
    // }

    // public static Map<Id, CarePreauth> InitializeCareAuth(Set<Id> caseIds)
    // {
    //     Map<Id, CarePreauth> mapCareAuth = new Map<Id, CarePreauth>();
    //     for(CarePreauth cpRec : [SELECT Id,Reason_for_Denial_Withdrawal__c,Order__c,Start_Date_of_Authorization__c ,End_Date_of_Authorization__c,Authorization_Reference_Number__c,Authorization_Outcome_Decision__c
    //         FROM CarePreauth WHERE Order__c =:caseIds]) {
    //         if(cpRec != null) {
    //             System.debug('cpRec--'+cpRec);

    //             if (!mapCareAuth.containsKey(cpRec.Order__c)) {
    //                 mapCareAuth.put(cpRec.Order__c,cpRec);
    //             }
    //         }
    //     }
    //     return mapCareAuth;
    // }

    // public static Map<Id, List<OrderItem>> InitializeOrderItem(Map<Id, List<Order>> mapOrdersId) {
    //     Map<Id, List<OrderItem>> mapOrderItem = new Map<Id, List<OrderItem>>();
        
    //     for(OrderItem otRec:[SELECT Id,Quantity,Product2.Name,Product2.ProductCode,OrderId,Service_Type__c FROM OrderItem WHERE OrderId=:mapOrdersId.keySet()])
    //     {
    //         if(otRec!=null)
    //         {
    //             System.debug('otRec--'+otRec);
    //             if(!mapOrderItem.containsKey(otRec.OrderId))
    //             {
    //                 mapOrderItem.put(otRec.OrderId,new List<OrderItem>());
    //             } 
    //             mapOrderItem.get(otRec.OrderId).add(otRec);
    //         }
    //     }
    //     return mapOrderItem;
    // }
   
    private static Map<String, Object> CreateAuthInformation(caseWrapperClass objWrapper, Case caseQueryRecord) {
        Map<String, Object> mapStrVsObject = new Map<String, Object>();
        System.debug('case--'+caseQueryRecord);

        if(caseQueryRecord.RecordTypeName__c == 'Order') {
            objWrapper.orderType = '1';
        } else if(caseQueryRecord.RecordTypeName__c == 'ReOrder') {
            objWrapper.orderType = '3';
        }

        // TODO: Review this code. What is going on here seems like ATD stuff also why is purchase plan included
        if(caseQueryRecord.Service_Type__c == 'LifeVest') {
            mapStrVsObject.put('WIP State',             caseQueryRecord.WIP_State__c);
            mapStrVsObject.put('KX Review Required',    caseQueryRecord.WIP_State__c == '30 KX Review - KX' ? 'Yes (default)' : 'No');
            // mapStrVsObject.put('Rev Rec Indicator',     caseQueryRecord.RRI__c);
            mapStrVsObject.put('Rev Rec Indicator',     caseQueryRecord.Department__c); // CHANGED FROM RRI TO DEPARTMENT; DID IT FOR ZCSI-1593;
            mapStrVsObject.put('F2F Expiration Date',   caseQueryRecord.Authorization_Expiration_Date__c);
            mapStrVsObject.put('Auth Status',           caseQueryRecord.AuthorizationStatus__c);
            mapStrVsObject.put('Dispensing Decision',   caseQueryRecord.Dispensing_Decision__c);

            // if(String.isNotBlank(caseQueryRecord.Purchaser_Plan__c)){
                //purchasePlanId.add(caseQueryRecord.Purchaser_Plan__c);
            // }
            // setOfAccId.add(caseQueryRecord.AccountId ?? caseQueryRecord.AccountId);
        }

        return mapStrVsObject;
    }

    private static void CreateAddressInformation(caseWrapperClass objWrapper, Account associatedCaseQueryAccount) {
        if(associatedCaseQueryAccount.ContactPointAddresses == null) {
            return;
        }

        Address BillingAddress, DeliverAddress;
        for(ContactPointAddress contactPointAddRecord : associatedCaseQueryAccount.ContactPointAddresses) {
            if(contactPointAddRecord.AddressType == 'Billing') {
                BillingAddress = contactPointAddRecord.Address;
            } else if(contactPointAddRecord.AddressType == 'Shipping') {
                DeliverAddress = contactPointAddRecord.Address;
            }
        }

        if(BillingAddress != null) {
            objWrapper.billingAddressFieldAddressLine1Field     = BillingAddress.getStreet();
            objWrapper.billingAddressFieldCityField             = BillingAddress.getCity();
            objWrapper.billingAddressFieldPostalCodeField       = BillingAddress.getPostalCode();
            objWrapper.billingAddressFieldStateField            = BillingAddress.getState();
        }

        if(DeliverAddress != null){
            objWrapper.deliveryAddressFieldAddressLine1Field    = DeliverAddress.getStreet();   //DeliverAddress.getStreet();
            objWrapper.deliveryAddressFieldCityField            = DeliverAddress.getCity();   //DeliverAddress.getCity();
            objWrapper.deliveryAddressFieldPostalCodeField      = DeliverAddress.getPostalCode();   //DeliverAddress.getPostalCode();
            objWrapper.deliveryAddressFieldStateField           = DeliverAddress.getState();   //DeliverAddress.getState();
        }
        System.debug(objWrapper);
    }

    private void CreatePatientAndServiceInformation(Map<Id, List<ContactContactRelation>> mapContactRelation, caseWrapperClass objWrapper, Case caseQueryRecord, Account associatedCaseQueryAccount) {

        if(mapContactRelation.get(caseQueryRecord.ContactId) != null) {
            for(ContactContactRelation ccr : mapContactRelation.get(caseQueryRecord.ContactId)){
                objWrapper.emergencyFieldFirstNameField = ccr.RelatedContact.FirstName;
                objWrapper.emergencyFieldLastNameField  = ccr.RelatedContact.LastName;
            }
        }

        objWrapper.accountGroupFieldIDField = caseQueryRecord.Department__c == null ? system.label.accountGroupFieldIDFieldTrue : system.label.accountGroupFieldIDFieldFalse;

        // TODO: This should not be hard coded and needs logic put behind
        //{In Prod, if there's an RRI Set this to 4, otherwise Set to 5}
        //{In Staging, if there's an RRI Set this to 4, otherwise Set to 3}
        // CREATE METADATA, TO MAP 3 FOR SANDBOXES, AND 5 PRODUTION, AND 4 IF RRI FOR BOTH

        // Boolean isRRI = caseQueryRecord.RRI__c != null;
        Boolean isRRI = caseQueryRecord.Department__c != null; // CHANGED FROM RRI TO DEPARTMENT; DID IT FOR ZCSI-1593; NOT REQUESTED, BUT MAKE SENSE, SINCE RRI IS NOT BEING POPULATED;

        Boolean isSandbox = Utils.inSandbox();
        String paramName = (isRRI ? 'RRI' : 'Std') + '_' + (isSandbox ? 'Sand' : 'Prod') + '_PatientFieldAccountGroupFieldID';
        objWrapper.PatientFieldAccountGroupFieldIDField = helperMappingVal.get(paramName).Value__c;

        // String RRIValue = isSandbox ? helperMappingVal.get('RRI_Sand_PatientFieldAccountGroupFieldID') : helperMappingVal.get('RRI_Prod_PatientFieldAccountGroupFieldID');
        // String notRRIValue = isSandbox ? helperMappingVal.get('Std_Sand_PatientFieldAccountGroupFieldID') : helperMappingVal.get('Std_Prod_PatientFieldAccountGroupFieldID');
        


        for(MemberPlan memberPlanRecord : associatedCaseQueryAccount.MemberPlans) {
            if(memberPlanRecord.PrimarySecondaryTertiary != 'Primary') {
                continue;
            }

            if(memberPlanRecord?.Coverage_Sheet_Type__c?.toLowerCase() == 'medicare') {
                objWrapper.placeOfServiceFieldIDField = returnStringifiedFieldWithFallback(EnumRecords.get('Independent Laboratory'), null);
            } else {
                objWrapper.placeOfServiceFieldIDField = returnStringifiedFieldWithFallback(EnumRecords.get('Home CDx'), null);
            }
        }

        objWrapper.hardshipDiscountPctField         = '0';
        objWrapper.isHardshipField                  = false;
        objWrapper.AuthRequired                     = caseQueryRecord.AuthorizationRequired__c;
    }

    private static void CreatePhysicianInformation(caseWrapperClass objWrapper, Case caseQueryRecord) {
        if(caseQueryRecord.Prescribing_Physician__c == null) {
            return;
        }
        
        Contact physicianContactRecord = caseQueryRecord?.Prescribing_Physician__r;
        caseWrapperClass.orderingDoctor objorderingDoctor = new caseWrapperClass.orderingDoctor();
            objorderingDoctor.firstField                = physicianContactRecord?.FirstName;
            objorderingDoctor.middleField               = physicianContactRecord?.MiddleName;
            objorderingDoctor.lastField                 = physicianContactRecord?.LastName;
            objorderingDoctor.addressLine1Field         = returnStringifiedFieldWithFallback(physicianContactRecord.MailingStreet, null);
            objorderingDoctor.addressLine2Field         = returnStringifiedFieldWithFallback(physicianContactRecord.MailingStateCode, null);
            objorderingDoctor.addressLine3Field         = returnStringifiedFieldWithFallback(physicianContactRecord.MailingCountry, null);
            objorderingDoctor.cityField                 = returnStringifiedFieldWithFallback(physicianContactRecord.MailingCity, null);
            objorderingDoctor.postalCodeField           = returnStringifiedFieldWithFallback(physicianContactRecord.MailingPostalCode, null);
            objorderingDoctor.stateField                = returnStringifiedFieldWithFallback(physicianContactRecord.MailingState, null);
            objorderingDoctor.npiField                  = physicianContactRecord?.NPI__c;
            objorderingDoctor.pecosField                = caseQueryRecord.PECOS_PACID__c != null;
            objorderingDoctor.phoneNumberField          = returnStringifiedFieldWithFallback(physicianContactRecord.Phone, null);
            objorderingDoctor.faxNumberField            = returnStringifiedFieldWithFallback(physicianContactRecord.Fax, null);
        objWrapper.orderingDoctor = objorderingDoctor;
    }

    private void CreateAccountInformation(caseWrapperClass objWrapper, Case caseQueryRecord) {
        if(caseQueryRecord.Account == null) {
            return;
        }

        Account caseAccountRecord = caseQueryRecord.Account;
            objWrapper.firstField                           = returnStringifiedFieldWithFallback(caseAccountRecord?.FirstName, null);
            objWrapper.middleField                          = returnStringifiedFieldWithFallback(caseAccountRecord?.MiddleName, null);
            objWrapper.lastField                            = returnStringifiedFieldWithFallback(caseAccountRecord?.LastName, null);
            objWrapper.birthDateField                       = returnStringifiedFieldWithFallback(caseAccountRecord?.PersonBirthdate, null);
            objWrapper.reimbursementPatientID               = returnStringifiedFieldWithFallback(caseAccountRecord?.WorkstationPatientID__c, '0');
            objWrapper.billingContactInfoPhoneNumberField   = returnStringifiedFieldWithFallback(caseAccountRecord?.Phone, null);
            objWrapper.SalesforceID                         = returnStringifiedFieldWithFallback(caseAccountRecord?.Id, null);
            objWrapper.SalesforceContactID                  = returnStringifiedFieldWithFallback(caseAccountRecord?.PersonContactId, null);
            objWrapper.brightreeIDField                     = returnStringifiedFieldWithFallback(caseAccountRecord?.BrightreePTKey__c, null);
            objWrapper.externalIDField                      = returnStringifiedFieldWithFallback(caseAccountRecord?.ZOLL_Patient_Id__c, null);                   //'H35896');
        objWrapper.genderField                              = returnStringifiedFieldWithFallback(EnumRecords.get(caseAccountRecord?.Sex__c), null);
    }

    public static String returnStringifiedFieldWithFallback(Date val, String fallback) {
        return String.valueOf(val) != null ? String.valueOf(val) : fallback;
    }
    public static String returnStringifiedFieldWithFallback(Decimal val, String fallback) {
        return String.valueOf(val) != null ? String.valueOf(val) : fallback;
    }
    public static String returnStringifiedFieldWithFallback(Integer val, String fallback) {
        return String.valueOf(val) != null ? String.valueOf(val) : fallback;
    }
    public static String returnStringifiedFieldWithFallback(Id val, String fallback) {
        return String.valueOf(val) != null ? String.valueOf(val) : fallback;
    }
    public static String returnStringifiedFieldWithFallback(String val, String fallback) {
        return String.valueOf(val) != null ? String.valueOf(val) : fallback;
    }

    // Create Payor information for message
    private void CreatePayorInformation(caseWrapperClass objWrapper, Case caseQueryRecord, Account associatedCaseQueryAccount) {
        if(caseQueryRecord.AccountId == null || associatedCaseQueryAccount.MemberPlans.isEmpty()) {
            return;
        }

        List<caseWrapperClass.Payor> PayorsList = new List<caseWrapperClass.Payor>();
        for(MemberPlan memberPlanRecord : associatedCaseQueryAccount.MemberPlans){
            caseWrapperClass.Payor objpayorsField = new caseWrapperClass.Payor();
                //objpayorsField.payorLevel             ='1';
                objpayorsField.payorLevel               = returnStringifiedFieldWithFallback(EnumRecords.get(memberPlanRecord.PrimarySecondaryTertiary), null);
                objpayorsField.groupNumber              = returnStringifiedFieldWithFallback(memberPlanRecord.GroupNumber, null);
                objpayorsField.relationship             = returnStringifiedFieldWithFallback(EnumRecords.get(memberPlanRecord.RelationshipToSubscriber), null);
                objpayorsField.startDate                = returnStringifiedFieldWithFallback(memberPlanRecord.EffectiveFrom, null);
                objpayorsField.RelationshipToSubscriber = returnStringifiedFieldWithFallback(memberPlanRecord.RelationshipToSubscriber, null);
                objpayorsField.SubscriberFirstName      = returnStringifiedFieldWithFallback(memberPlanRecord.Subscriber_First_Name__c, null);
                objpayorsField.SubscriberLastName       = returnStringifiedFieldWithFallback(memberPlanRecord.Subscriber_Last_Name__c, null);
                objpayorsField.IncludeOnSO              = true;

                // LUAN: 2024-05-21;
                // TODO: LINK POLICY NUMBER AND DEDUCTIBLE FIELD.
                // POSSIBILITY OF GETTING DATA FROM PURCHASER PLAN ON Bill_To__r RELATIONSHIP.
                objpayorsField.policyNumber             = returnStringifiedFieldWithFallback(memberPlanRecord.HCNMemberId__c, null);
                objpayorsField.deductibleField          = returnStringifiedFieldWithFallback(memberPlanRecord.In_Network_Deductible_Limit__c?.intValue(), null);

                // System.debug('In_Network_Pay_Percentage--'+String.valueOf(memberPlanRecord.Plan.In_Network_Pay_Percentage__c));

                objpayorsField.payPercentField          = returnStringifiedFieldWithFallback(memberPlanRecord.In_Network_Coinsurance_Percentage__c, '0');

                if(caseQueryRecord.Service_Type__c == 'LifeVest') {
                    objpayorsField.brightreeIDField     = returnStringifiedFieldWithFallback(memberPlanRecord.Plan.Brightree_Payer_Id__c, null);
                } else {
                    objpayorsField.brightreeIDField     = returnStringifiedFieldWithFallback(memberPlanRecord.Plan.Brightree_Payer_Id_CDx__c, null);
                }

                objpayorsField.AuthRequired             = caseQueryRecord.Integration_Authorization_Required__c;

                // Pre Auth information
                // TODO: Check if we have multiple records, what do we do.
                for (CarePreauth carePreauthRecord : caseQueryRecord.Care_Preauths__r) {
                    objpayorsField.PAREffectiveDate     = carePreauthRecord?.Start_Date_of_Authorization__c;
                    objpayorsField.PARExpirationDate    = carePreauthRecord?.End_Date_of_Authorization__c;
                    objpayorsField.PARNumber            = carePreauthRecord?.Authorization_Reference_Number__c;
                    objpayorsField.PARDescriptionField  = carePreauthRecord?.Authorization_Outcome_Decision__c;
                    objpayorsField.LogPar               = caseQueryRecord.WIP_State__c != '10 Appeals';
                }
            PayorsList.add(objpayorsField);
        }
        
        // Update Payors with created list
        if(PayorsList != null) {
            objWrapper.payorsField = PayorsList;
        }
        
        // Update branchfield information on the main object
        for(MemberPlan memberPlanRecord : associatedCaseQueryAccount.MemberPlans) {
            if(memberPlanRecord.PrimarySecondaryTertiary != 'Primary') { continue; }

            if(caseQueryRecord.Service_Type__c == 'HFMS' && memberPlanRecord.Coverage_Sheet_Type__c == 'MediCare')
            {
                objWrapper.branchFieldIDField           = returnStringifiedFieldWithFallback(EnumRecords.get('PARSIPPANY'), null);
                objWrapper.branchFieldValueField        = 'PARSIPPANY';
                objWrapper.facilityFieldIDField         = returnStringifiedFieldWithFallback(EnumRecords.get('ZOLL Lab Services Parsippany'), null);
                objWrapper.facilityFieldValueField      = 'PARSIPPANY';
            }
            else if(caseQueryRecord.Service_Type__c == 'HST' && memberPlanRecord.Coverage_Sheet_Type__c == 'MediCare')
            {
                objWrapper.branchFieldIDField           = returnStringifiedFieldWithFallback(EnumRecords.get('SAN JOSE'), null);
                objWrapper.branchFieldValueField        = 'San Jose';
                objWrapper.facilityFieldIDField         = returnStringifiedFieldWithFallback(EnumRecords.get('ZOLL Lab Services San Jose'), null);
                objWrapper.facilityFieldValueField      = 'San Jose';
            }
            else
            {
                objWrapper.branchFieldIDField           = returnStringifiedFieldWithFallback(EnumRecords.get('PITTSBURGH'), null);
                objWrapper.branchFieldValueField        = 'Pittsburgh';
                // objWrapper.facilityFieldIDField      = returnStringifiedFieldWithFallback(EnumRecords.get('PITTSBURGH'), null);
                objWrapper.facilityFieldIDField         = returnStringifiedFieldWithFallback(EnumRecords.get('ZOLL Lab Services Pittsburgh'), null);
                objWrapper.facilityFieldValueField      = 'Pittsburgh';
            }
            break;
        }
    }

    private caseWrapperClass.SalesOrder CreateSalesOrderInformation(Case caseRecord, Case caseQueryRecord, Account associatedCaseQueryAccount) {
        caseWrapperClass.SalesOrder objsalesOrder = new caseWrapperClass.SalesOrder();
        objsalesOrder.ScheduledDeliveryDateTimeField = caseQueryRecord?.Service_Start_Date__c?.toString()?.replace(' ', 'T');

        // objsalesOrder.ScheduledDeliveryDateTimeField = Integer.valueOf(relOrRec.Delivery_Date_On_or_Before__c)!=null?Integer.valueOf(relOrRec.Delivery_Date_On_or_Before__c):null;
        // objsalesOrder.StopDateField=String.valueOf(relOrRec.EndDate)!=null?String.valueOf(relOrRec.EndDate):'';
        // objsalesOrder.StopReasonField='1'; //Integer.valueOf(relOrRec.Reason_Code__c)!=null?Integer.valueOf(relOrRec.Reason_Code__c):null;

        if(caseQueryRecord.Service_Type__c != 'LifeVest') {
            // objsalesOrder.SalesOrderClassificationFieldIDField = 'New Order'+' '+String.valueOf(caseQueryRecord.Service_Type__c);
            String SalesOrderClassificationFieldIDFieldValue = ('SalesOrderClassificationFieldIDField_New Order '+String.valueOf(caseQueryRecord.Service_Type__c)).toUpperCase().replaceAll(' ', '_');
            System.debug(SalesOrderClassificationFieldIDFieldValue);
            objsalesOrder.SalesOrderClassificationFieldIDField = EnumRecords_MdtName.get(SalesOrderClassificationFieldIDFieldValue);
        }
        if(caseQueryRecord.Service_Type__c == 'LifeVest') {
            objsalesOrder.SalesOrderClassificationFieldIDField = 'New Order';
        }

        for(MemberPlan memRec : associatedCaseQueryAccount.MemberPlans) {
            // We Only want to adjust this info base off of the Primary insurance
            if(memRec.PrimarySecondaryTertiary!='Primary') {
                continue;
            }

            System.debug('coverage--'+memRec.Coverage_Sheet_Type__c);

            // Place of service
            if(memRec?.Coverage_Sheet_Type__c?.toLowerCase() == 'medicare'){
                objsalesOrder.placeOfServiceFieldIDField    = returnStringifiedFieldWithFallback(EnumRecords.get('Independent Laboratory'), null);
            } else {
                objsalesOrder.placeOfServiceFieldIDField    = returnStringifiedFieldWithFallback(EnumRecords.get('Home CDx'), null);
            }
            
            // Branch field 
            if(caseQueryRecord.Service_Type__c == 'HFMS' && memRec.Coverage_Sheet_Type__c == 'MediCare') {
                objsalesOrder.branchFieldIDField            = returnStringifiedFieldWithFallback(EnumRecords.get('PARSIPPANY'), null);
                objsalesOrder.branchFieldValueField         = 'PARSIPPANY';
                objsalesOrder.facilityFieldIDField          = returnStringifiedFieldWithFallback(EnumRecords.get('ZOLL Lab Services Parsippany'), null);
                objsalesOrder.facilityFieldValueField       = 'PARSIPPANY';
                continue;
            } 
            
            if(caseQueryRecord.Service_Type__c == 'HST' && memRec.Coverage_Sheet_Type__c == 'MediCare') {
                objsalesOrder.branchFieldIDField            = returnStringifiedFieldWithFallback(EnumRecords.get('SAN JOSE'), null);
                objsalesOrder.branchFieldValueField         = 'San Jose';
                objsalesOrder.facilityFieldIDField          = returnStringifiedFieldWithFallback(EnumRecords.get('ZOLL Lab Services San Jose'), null);
                objsalesOrder.facilityFieldValueField       = 'San Jose';
                continue;
            } 

            // IF ANY OTHER OPTION
            objsalesOrder.branchFieldIDField                = returnStringifiedFieldWithFallback(EnumRecords.get('PITTSBURGH'), null);
            objsalesOrder.branchFieldValueField             = 'Pittsburgh';
            // objsalesOrder.facilityFieldIDField           = returnStringifiedFieldWithFallback(EnumRecords.get('PITTSBURGH'), null);
            objsalesOrder.facilityFieldIDField              = returnStringifiedFieldWithFallback(EnumRecords.get('ZOLL Lab Services Pittsburgh'), null);
            objsalesOrder.facilityFieldValueField           = 'Pittsburgh';

            // We did what we wanted to do since there can only be one primary break out
            break;
        }

        objsalesOrder.WIPStateKeyField                              = returnStringifiedFieldWithFallback(CaseMappings.wipStateLabelsToMappings.get(caseQueryRecord.WIP_State__c ?? '')?.Brightree_Value__c, null);
        objsalesOrder.OrderingDoctorFieldAddressLine1Field          = returnStringifiedFieldWithFallback(caseQueryRecord.Prescribing_Physician__r.MailingStreet, null);
        objsalesOrder.OrderingDoctorFieldCityField                  = returnStringifiedFieldWithFallback(caseQueryRecord.Prescribing_Physician__r.MailingCity, null);
        objsalesOrder.OrderingDoctorFieldPostalCodeField            = returnStringifiedFieldWithFallback(caseQueryRecord.Prescribing_Physician__r.MailingPostalCode, null);
        objsalesOrder.OrderingDoctorFieldStateField                 = returnStringifiedFieldWithFallback(caseQueryRecord.Prescribing_Physician__r.MailingState, null);
        objsalesOrder.OrderingDoctorFieldNPIField                   = returnStringifiedFieldWithFallback(caseQueryRecord.Prescribing_Physician__r.NPI__c, null);
        objsalesOrder.OrderingDoctorFirstField                      = returnStringifiedFieldWithFallback(caseQueryRecord.Prescribing_Physician__r.FirstName, null);
        objsalesOrder.OrderingDoctorLastField                       = returnStringifiedFieldWithFallback(caseQueryRecord.Prescribing_Physician__r.LastName, null);
        objsalesOrder.RenderingProviderFieldFacilityFieldIDField    = objsalesOrder.facilityFieldIDField;
        objsalesOrder.RenderingProviderFieldFacilityFieldValueField = objsalesOrder.facilityFieldValueField;
        objsalesOrder.SalesforceID                                  = String.valueOf(caseQueryRecord.Id);

        // TODO: Hardcoded? I think these should be but making a note
        objsalesOrder.CoverageVerifiedField                         = true;
        objsalesOrder.InsuranceVerifiedField                        = true;


        // TODO: ZCSI-792
        // TODO: CREATE OR LOCATE FIELD ON SALESFORCE, AND MAP VALUES TO METADATA
        Boolean pwkRequired = false;
        objsalesOrder.eClaimsAttachmentField                        = pwkRequired;

        if (objsalesOrder.eClaimsAttachmentField) {
            // objsalesOrder.eClaimsAttachmentNumber                   = 'M35322';
            // objsalesOrder.eClaimsTransCodeField                     = 'FX - By Fax';
            // objsalesOrder.eClaimsTypeCodeField                      = 'M1 - Medical Records Attachment';
            // objsalesOrder.eClaimsAttachmentNumber                   = helperMappingVal.get('pwkRequired_eClaimsAttachmentNumber').Value__c;
            objsalesOrder.eClaimsTransCodeField                     = helperMappingVal.get('pwkRequired_eClaimsTransCodeField').Value__c;
            objsalesOrder.eClaimsTypeCodeField                      = helperMappingVal.get('pwkRequired_eClaimsTypeCodeField').Value__c;
        }

        for (CarePreauth casePreauthRecord : caseQueryRecord.Care_Preauths__r) {
            objsalesOrder.CustomFieldAuthOutcome                    = returnStringifiedFieldWithFallback(EnumRecords.get(casePreauthRecord.Authorization_Outcome_Decision__c), null);
            // objsalesOrder.CustomFieldAuthOutcome                    = returnStringifiedFieldWithFallback(EnumRecords.get(casePreauthRecord.Reason_for_Denial_Withdrawal__c), null);
        }

        // objsalesOrder.CustomFieldZeroRevenue                     = caseQueryRecord.Department__c;
        // objsalesOrder.CustomFieldDowncodeReason                  = caseQueryRecord.Downcode_Reason__c != null ? '1' : '0';
        objsalesOrder.SalesOrderAutoConfirmInfoFieldAutoConfirmField = caseQueryRecord.WIP_State__c == '41 Confirmation Pending';
        objsalesOrder.externalIDField                               = caseQueryRecord.Id;

        return objsalesOrder;
    }

    private static List<caseWrapperClass.SalesOrderItem> CreateSalesOrderItems(Case caseRecord) {
        List<caseWrapperClass.SalesOrderItem> salesOrderItemsList   = new List<caseWrapperClass.SalesOrderItem>();
        
        caseWrapperClass.SalesOrderItem objSalesOrderItemsField = new caseWrapperClass.SalesOrderItem();
            objSalesOrderItemsField.IsOffTheShelf       = caseRecord.Off_the_Shelf__c;
            objSalesOrderItemsField.lengthOfNeed        = returnStringifiedFieldWithFallback(caseRecord?.Estimated_Length_Of_Need__c?.intValue(), null);
            objSalesOrderItemsField.lengthOfNeedUnits   = returnStringifiedFieldWithFallback(caseRecord.Estimated_Length_Of_Need_Units__c, null);
            objSalesOrderItemsField.ServiceType         = returnStringifiedFieldWithFallback(caseRecord.Service_Type__c, null);
        salesOrderItemsList.add(objSalesOrderItemsField);

        return salesOrderItemsList;
    }

    private static void CreateDiagnosisCodes(caseWrapperClass objWrapper, Case caseQueryRecord) {
        if(caseQueryRecord.HealthConditions__r.isEmpty() || caseQueryRecord.HealthConditions__r == null) {
            return;
        }
        
        Integer i = 0;
        List<caseWrapperClass.DiagnosisCode> DiagnosisCodesList = new List<caseWrapperClass.DiagnosisCode>();
        for(HealthCondition relDiaRec : caseQueryRecord.HealthConditions__r) { 
            i++;
            caseWrapperClass.DiagnosisCode objSalesdiagnosisCodes= new caseWrapperClass.DiagnosisCode();
                objSalesdiagnosisCodes.icdCode=String.valueOf(relDiaRec.Code_Set_Code__c)!=null?String.valueOf(relDiaRec.Code_Set_Code__c):null;

                if(relDiaRec.Code_Set__r != null) {
                    objSalesdiagnosisCodes.description = returnStringifiedFieldWithFallback(relDiaRec?.Code_Set__r?.CodeDescription, null);
                }

                objSalesdiagnosisCodes.diagType = '2';
                objSalesdiagnosisCodes.selectedForUse = true;
                objSalesdiagnosisCodes.sequence = String.valueOf(i);
            DiagnosisCodesList.add(objSalesdiagnosisCodes);
        }


        if(DiagnosisCodesList != null) {
            System.debug('DiagnosisCodesList--'+DiagnosisCodesList);
            objWrapper.diagnosisCodesField = DiagnosisCodesList;
        }
    }

    private SalesforceUpdates__e CreateCustomEvent(Map<String, Object> mapStrVsObject, List<caseWrapperClass> listWrapper, Case caseQueryRecord, List<Task> relatedTasks) {
        Account caseAccountRecord = caseQueryRecord.Account;

        SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
            customEvent.External_Ids__c         = JSON.serialize(buildExternalIdsMap(caseAccountRecord));
            customEvent.Object_Type__c          = 'Case';
            customEvent.Event_Type__c           = globalEventType; 
            customEvent.RecordId__c             = caseQueryRecord.Id;
            customEvent.LastModifiedByID__c     = caseQueryRecord.LastModifiedbyId;
    
        // Get all of the fields on the object
        // List<Task> relatedTasks = caseQueryRecord.Tasks;
        List<Content_Suite_Documents__c> relatedDocuments = caseQueryRecord.Content_Suite_Documents__r;
        
        // Get all tasks serialize them for the BT_notesfield
        // List<Map<String, Object>> sendingTasks = TasksService.generateBTIntegrationTasks(relatedTasks, new Map<Id, Case>(new List<Case>{caseRecord}));

        List<Map<String, Object>> sendingTasks = BuildTasks(relatedTasks, caseQueryRecord.Service_Type__c, caseAccountRecord);
        customEvent.BT_Notes__c = JSON.serialize(sendingTasks);

        List<Map<String, Object>> sendingDocuments = BuildDocuments(relatedDocuments);
        customEvent.BT_Documents__c = JSON.serialize(sendingDocuments);

        String jsonString = JSON.serialize(listWrapper);
        jsonString = jsonString.substring(1, jsonString.length() - 1);

        if(mapStrVsObject == null) {
            customEvent.ChangedFields__c = jsonString;
        } else {
            Map<String, Object> mergedMap = BrightreeBillingHelper_Utils.mergeStringMaps(jsonString, JSON.serialize(mapStrVsObject));
            customEvent.ChangedFields__c = JSON.serialize(mergedMap);
        }

        return customEvent;
    }

    private void PublishEvents(List<SalesforceUpdates__e> eventsToPublish, Set<Id> caseIds) {
        if (eventsToPublish.isEmpty()) {
            return;
        }

        EventBus.publish(eventsToPublish);
        ErrorLogger.logError('Events' ,'Trigger', globalEventClass , 'BuildSendToBilling','', JSON.serialize(eventsToPublish), null, eventsToPublish.get(0).RecordId__c);
    }
 
    private static Task createSendToBillingTask(Case newCaseRecord, Case oldCaseRecord) {
        System.debug('createSendToBillingTask');

        Map<String, Object> params = new Map<String, Object>();
            params.put('Case', newCaseRecord);
            params.put('Case_Old', oldCaseRecord);

        System.debug(params);

        System.debug(JSON.serialize(params));
       // System.debug(JSON.serializePretty(params));

        Flow.Interview.Send_Details_To_BT_AutoLaunched sendDetailsToBT = new Flow.Interview.Send_Details_To_BT_AutoLaunched(params);

        sendDetailsToBT.start();
        System.debug(sendDetailsToBT.getVariableValue('created_task'));

        Task taskRecordFromFlow = (Task) sendDetailsToBT.getVariableValue('created_task');
        return taskRecordFromFlow;
    }

    private static Map<String, String> buildExternalIdsMap(Account relatedAccount) {
        Map<String, String> result = new Map<String, String>();
            result.put('HNumber__c', relatedAccount.HNumber__c);
            result.put('MNumber__c', relatedAccount.MNumber__c);
            result.put('SNumber__c', relatedAccount.SNumber__c);
            result.put('ZNumber__c', relatedAccount.ZNumber__c);
        return result;
    }

    private static Map<String, BrightreeBillingHelperMapping__mdt> helperMapping() {
        Map<String, BrightreeBillingHelperMapping__mdt> mappings = new Map<String, BrightreeBillingHelperMapping__mdt>();
        for (BrightreeBillingHelperMapping__mdt mapping : BrightreeBillingHelperMapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    }

    private static List<Map<String, Object>> BuildTasks(List<Task> relatedTasks, String serviceType, Account caseAccountRecord) { 

        // Set up mappings
        Map<String, TaskTypeMapping> mappings;
        mappings = TaskTypeMapping.getMappings(serviceType);

        // build what we want to have for the specific tasks
        List<Map<String, Object>> CaseRelatedTasks = new List<Map<String, Object>>();
        for(Task task : relatedTasks) {
            Map<String, Object> newTask = TasksService.taskWithEnumsAsMap(task, serviceType);
            // TODO: Description FIELD NEEDS TO COME FROM BRIGHTREE COMMENTS;
            newTask.put('AccountId', caseAccountRecord.Id);
            newTask.put('Type', mappings.get(task.Type)?.type);
            newTask.put('Task_Type__c', mappings.get(task.Type)?.taskType);
            newTask.put('ZollPatientId', caseAccountRecord.ZOLL_Patient_Id__c);
            CaseRelatedTasks.add(newTask);
        }
        return CaseRelatedTasks;
    }

    // ZCSI-1007
    // Create a List of Documents and send them on the SalesforceEvent on the BT_Documents__c field;
    private static List<Map<String, Object>> BuildDocuments(List<Content_Suite_Documents__c> relatedDocuments) { 

        List<Map<String, String>> documentList = new List<Map<String, String>>();
        for(Content_Suite_Documents__c documentRecord : relatedDocuments) {
            Map<String, String> documentPayload = SendContentSuiteDocuments.createPayloadFromDocument(documentRecord);
            documentList.add(documentPayload);
        }
        return documentList;

    }

    /* Method Name: captureEOUChanges
    * Description: The objectname, records updated via trigger are passed as parameters to this method. The method does the following things namely:
    * Retreive all the external Id fields and their values in a Map - Map<Id, Map<String, object>> externalFieldsMap
    * Retreive specific End of use (EOU) fields that were edited on trigger update operation, it checks for null values and if not null, only then adds it to the Map - Map<Id, Map<String, object>> changedFieldsMap
    * There is a validation check to confirm if the record is not updated by integration User, if it is then we do not want to send this message to AWS event bridge, 
    * because the record is likely updated by integration team in the first place
    * Finally, it will create a platform event for every record that has been triggered (bulkified) and then published to AWS event bridge.
    * */
    public static void captureCasePrescriberChanges(List<Case> newCases, Map<Id, Case> oldCasesMap) {
        try{
            List<SalesforceUpdates__e> eventsToPublish = new List<SalesforceUpdates__e>();
            
            Map<sObject, sObject> mapCaseOldNew = new Map<sObject, sObject> ();
            Set<Id> accountIds = new Set<Id>();
            Set<String> npiSet = new Set<String>();
            Set<Id> userIds = new Set<Id>();
            for (Case newCase : newCases) {
                Case oldCase = oldCasesMap.get(newCase.Id);
                mapCaseOldNew.put((sObject) newCase, (sObject) oldCase);
                accountIds.add(newCase.AccountId);
                npiSet.add(newCase.NPI__c);
                userIds.add(newCase.LastModifiedbyId);
            }

            Id integrationUserId = platformEventsTriggerHelper.getIntegegrationUserId();

            Map<Id, Account> mapAccts = new Map<Id, Account>([
                SELECT Id, HNumber__c, SNumber__c, ZNumber__c, MNumber__c, BrightreePTKeyLV__c, BrightreePTKey__c 
                FROM Account 
                WHERE Id IN :accountIds
            ]);

            Map<Id, Contact> mapContacts = new Map<Id, Contact>([
                SELECT NPI__c, FirstName, MiddleName, LastName, MailingStreet, MailingCity, MailingState, MailingPostalCode, MailingStateCode, Phone, Fax 
                FROM Contact 
                WHERE NPI__c IN :npiSet
            ]);

            Map<Id, User> mapUsers = new Map<Id, User>([
                SELECT Id, Name 
                FROM User 
                WHERE Id IN :userIds
            ]);


            Map<Id, Map<String, object>> changedFieldsMap = platformEventsTriggerHelper.getChangedFields('Case', mapCaseOldNew);
            Map<Id, Map<String, object>> externalFieldsMap = platformEventsTriggerHelper.getExternalFields('Case', newCases);

            for (Case newCase : newCases) {
                Boolean changedByIntegration = (newCase.LastModifiedbyId == integrationUserId);
                if(changedByIntegration) {
                    continue;
                }

                Contact contactRecord = mapContacts.get(newCase.Prescribing_Physician__c);
                Map<String, Object> mapPrescriberUpdates = new Map<String, Object>();
                    mapPrescriberUpdates.put('OrderingDoctorFieldNPIField',             contactRecord?.NPI__c);
                    mapPrescriberUpdates.put('OrderingDoctorFirstField',                contactRecord?.FirstName);
                    mapPrescriberUpdates.put('OrderingDoctorMiddleField',               contactRecord?.MiddleName);
                    mapPrescriberUpdates.put('OrderingDoctorLastField',                 contactRecord?.LastName);
                    mapPrescriberUpdates.put('OrderingDoctorFieldAddressLine1Field',    contactRecord?.MailingStreet);
                    mapPrescriberUpdates.put('OrderingDoctorFieldCityField',            contactRecord?.MailingCity);
                    // mapPrescriberUpdates.put('OrderingDoctorFieldStateField',        contactRecord?.MailingState);
                    mapPrescriberUpdates.put('OrderingDoctorFieldPostalCodeField',      contactRecord?.MailingPostalCode);
                    mapPrescriberUpdates.put('OrderingDoctorFieldStateField',           contactRecord?.MailingStateCode);
                    mapPrescriberUpdates.put('OrderingDoctorFieldPhoneField',           contactRecord?.Phone);
                mapPrescriberUpdates.put('OrderingDoctorFieldFaxField',             contactRecord?.Fax);


                Map<String, Object> changedFields = changedFieldsMap.get(newCase.Id);
                Map<String, Object> externalFields = externalFieldsMap.get(newCase.Id);

                // If there are changes, create a CustomAccountChangeEvent and populate fields
                if (!changedFields.isEmpty()) {
                    User userRecord = mapUsers.get(newCase.LastModifiedbyId);
                    Boolean isLifeVest = newCase.Service_Type__c.contains('LifeVest');

                    SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
                        customEvent.Object_Type__c          = 'Case';
                        customEvent.Event_Type__c           = isLifeVest ? 'Lifevest Prescriber Update' : 'CDx Prescriber Update';
                        customEvent.RecordId__c             = newCase.Id;
                        customEvent.LastModifiedByID__c     = newCase.LastModifiedbyId;
                        customEvent.LastModifiedByUser__c   = userRecord?.Name;
                        customEvent.RecordTypeId__c         = newCase.RecordTypeId;
                        customEvent.ChangedFields__c        = JSON.serialize(mapPrescriberUpdates); 
                        customEvent.External_Ids__c         = JSON.serialize(externalFields);                
                    eventsToPublish.add(customEvent);
                }
            }

            // Publish the custom events
            if (!eventsToPublish.isEmpty()) {
                EventBus.publish(eventsToPublish);
                ErrorLogger.logError('Events' ,'Trigger', 'BrightreeBillingHelper', 'captureCasePrescriberChanges','', JSON.serialize(eventsToPublish), null, null);
            }
        } catch(Exception err) {
            System.debug('Exception=' + err);
            //ErrorLogger.logError('Exception','Trigger', 'BrightreeBillingHelper', 'captureCasePrescriberChanges', '',null, err, null);
        }
    }
}
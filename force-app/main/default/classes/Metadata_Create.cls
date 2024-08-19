public class Metadata_Create{

    public static void startDeployment() {
        deployTaskTypeMdt();
        deployBrightreeBillingHelperMdt();
        deployEnumMdt();
    }

    public static void deployTaskTypeMdt() {
        List<List<String>> mapNewValues = new List<List<String>>();
            mapNewValues.add(new List<String>{'AP_Medical_Record_Request', 'AP Medical Record Request', '82', 'Patient Note'});
            mapNewValues.add(new List<String>{'Authorization_Denied', 'Authorization Denied', '133', 'Patient Note'});
            mapNewValues.add(new List<String>{'COB_Insurance_Termed', 'COB Insurance Termed', '114', 'Patient Note'});
            mapNewValues.add(new List<String>{'COB_POD', 'COB - POD', '118', 'Patient Note'});
            mapNewValues.add(new List<String>{'COB_Documents_Needed', 'COB Documents Needed', '239', 'Patient Note'});
            mapNewValues.add(new List<String>{'COLL_Documents_Needed_EX', 'COLL - Documents Needed EX', '10033', 'Patient Note'});
            mapNewValues.add(new List<String>{'CONTRACTED_Rehab_Lease_EX', 'CONTRACTED/Rehab Lease EX', '34', 'Patient Note'});
            mapNewValues.add(new List<String>{'EAA_Medical_Records_Request', 'EAA Medical Records Request', '237', 'Patient Note'});
            mapNewValues.add(new List<String>{'FRS_Authorization', 'FRS Authorization', '0', 'PAR Task'});
            mapNewValues.add(new List<String>{'FRS_Documents', 'FRS Documents', '0', 'Patient Note'});
            mapNewValues.add(new List<String>{'Initial_Documents_Needed_EX', 'Initial Documents Needed EX', '238', 'Patient Note'});
            mapNewValues.add(new List<String>{'KX_Denial_Corrected_Docs', 'KX Denial Corrected Docs', '60', 'CMN'});
            mapNewValues.add(new List<String>{'KX_Medicare_New_PA_Required', 'KX Medicare New PA Required', '61', 'CMN'});
            mapNewValues.add(new List<String>{'LOA', 'LOA', '75', 'PAR Task'});
            mapNewValues.add(new List<String>{'PA_Alterations_not_Initialed_and_Dated', 'PA Alterations not Initialed and Dated', '90', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_Date_Span_Greater_than_48_Hours', 'PA Date Span Greater than 48 Hours', '92', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_Delivery_Address_Missing', 'PA Delivery Address Missing', '91', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_Demographic_Page_not_Received', 'PA Demographic Page not Received', '100', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_Incorrect_Date', 'PA Incorrect Date', '93', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_Need_Revised_PA_Form', 'PA Need Revised PA Form', '94', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_Not_Dated', 'PA Not Dated', '95', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_Not_Legible', 'PA Not Legible', '101', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_Not_Signed', 'PA Not Signed', '96', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_Patient_Fit_PA_Not_Received', 'PA Patient Fit, PA Not Received', '234', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_Serial_Numbers', 'PA Serial Numbers', '102', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_Signature_Page_not_Received', 'PA Signature Page not Received', '103', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_SNF_Info', 'PA SNF Info', '97', 'Patient Note'});
            mapNewValues.add(new List<String>{'PA_Wear_Checklist_not_Received', 'PA Wear Checklist not Received', '104', 'Patient Note'});
            mapNewValues.add(new List<String>{'Patient_Engagement_PEI', 'Patient Engagement (PEI)', '143', 'Patient Note'});
            mapNewValues.add(new List<String>{'Reoccurring_Documents_Needed', 'Reoccurring Documents Needed', '235', 'Patient Note'});
            mapNewValues.add(new List<String>{'SNF_NEED_NEW_POD', 'SNF NEED NEW POD', '98', 'Patient Note'});
            mapNewValues.add(new List<String>{'SNF_Rehab_Lease_EX', 'SNF/Rehab Lease EX', '111', 'Patient Note'});
            mapNewValues.add(new List<String>{'Transition_of_Care_30_Day_Internal', 'Transition of Care (30 Day - Internal)', '171', 'Patient Note'});
            mapNewValues.add(new List<String>{'Transition_of_Care', 'Transition of Care', '170', 'Patient Note'});
            mapNewValues.add(new List<String>{'Luan_Test', 'Luan_Test', '10013', 'Patient Note'});
        for (List<String> values : mapNewValues) {
            Map<String, Object> newRecordMap = new Map<String, Object>();
                newRecordMap.put('Assigned_To__c', '115');   // Text(5)
                newRecordMap.put('Date_Interval__c', 0);   // Number(18,0)
                newRecordMap.put('Priority__c', 'Low');   // Text(255)
                newRecordMap.put('State__c', 'Unlocked');   // Text(255)
                newRecordMap.put('Status__c', 'Open');   // Text(255)
                newRecordMap.put('Subject__c', values.get(1));   // Text(255)
                newRecordMap.put('Task_Type__c', values.get(3));   // Text(255)
                newRecordMap.put('Type__c', values.get(2));   // Text(255)
            Metadata_Create.updateAndDeployMetadata('Task_Type_Mapping_LV__mdt', values.get(0), values.get(1), newRecordMap);
        }
    }

    public static void deployBrightreeBillingHelperMdt() {
        List<List<String>> mapNewValues = new List<List<String>>();
            mapNewValues.add(new List<String>{'pwkRequired_eClaimsAttachmentNumber', 'pwkRequired_eClaimsAttachmentNumber', 'M35322'});
            mapNewValues.add(new List<String>{'pwkRequired_eClaimsTransCodeField', 'pwkRequired_eClaimsTransCodeField', 'FX - By Fax'});
            mapNewValues.add(new List<String>{'pwkRequired_eClaimsTypeCodeField', 'pwkRequired_eClaimsTypeCodeField', 'M1 - Medical Records Attachment'});
            mapNewValues.add(new List<String>{'RRI_Prod_PatientFieldAccountGroupFieldID', 'RRI_Prod_PatientFieldAccountGroupFieldID', '4'});
            mapNewValues.add(new List<String>{'RRI_Sand_PatientFieldAccountGroupFieldID', 'RRI_Sand_PatientFieldAccountGroupFieldID', '4'});
            mapNewValues.add(new List<String>{'Std_Prod_PatientFieldAccountGroupFieldID', 'Std_Prod_PatientFieldAccountGroupFieldID', '5'});
            mapNewValues.add(new List<String>{'Std_Sand_PatientFieldAccountGroupFieldID', 'Std_Sand_PatientFieldAccountGroupFieldID', '3'});
        for (List<String> values : mapNewValues) {
            Map<String, Object> newRecordMap = new Map<String, Object>();
                newRecordMap.put('Value__c', values.get(2));   // Text(255)
            Metadata_Create.updateAndDeployMetadata('BrightreeBillingHelperMappings__mdt', values.get(0), values.get(1), newRecordMap);
        }
    }

    public static void deployEnumMdt() {
        List<List<String>> mapNewValues = new List<List<String>>();
            mapNewValues.add(new List<String>{'SOClassFieldID_COB_HFMS', 'COB HFMS', '4', 'SalesOrderClassificationFieldIDField'});
            mapNewValues.add(new List<String>{'SOClassFieldID_NEW_ORDER_CEM', 'NEW ORDER CEM', '7', 'SalesOrderClassificationFieldIDField'});
            mapNewValues.add(new List<String>{'SOClassFieldID_NEW_ORDER_HFMS', 'NEW ORDER HFMS', '2', 'SalesOrderClassificationFieldIDField'});
            mapNewValues.add(new List<String>{'SOClassFieldID_NEW_ORDER_HST', 'NEW ORDER HST', '8', 'SalesOrderClassificationFieldIDField'});
            mapNewValues.add(new List<String>{'SOClassFieldID_NEW_ORDER_MCT', 'NEW ORDER MCT', '1', 'SalesOrderClassificationFieldIDField'});
            mapNewValues.add(new List<String>{'SOClassFieldID_SUBSEQUENT_ORDER_HFMS', 'SUBSEQUENT ORDER HFMS', '6', 'SalesOrderClassificationFieldIDField'});

            mapNewValues.add(new List<String>{'SOClassFieldID_LV_Change_of_Benefits', 'Change of Benefits', '4', 'SalesOrderClassificationFieldIDField'});
            mapNewValues.add(new List<String>{'SOClassFieldID_LV_FitCreditPendNewSetup', 'Fit Credit Pending - New Setup', '6', 'SalesOrderClassificationFieldIDField'});
            mapNewValues.add(new List<String>{'SOClassFieldID_LV_FitCreditPendSecondUse', 'Fit Credit Pending - Second Use', '7', 'SalesOrderClassificationFieldIDField'});
            mapNewValues.add(new List<String>{'SOClassFieldID_LV_New_Set_Up', 'New Set Up', '3', 'SalesOrderClassificationFieldIDField'});
            mapNewValues.add(new List<String>{'SOClassFieldID_LV_Reactivation', 'Reactivation', '1', 'SalesOrderClassificationFieldIDField'});
            mapNewValues.add(new List<String>{'SOClassFieldID_LV_Second_Use', 'Second Use', '2', 'SalesOrderClassificationFieldIDField'});
            mapNewValues.add(new List<String>{'SOClassFieldID_LV_SoftAid_Transfer', 'SoftAid Transfer', '5', 'SalesOrderClassificationFieldIDField'});
        for (List<String> values : mapNewValues) {
            Map<String, Object> newRecordMap = new Map<String, Object>();
                newRecordMap.put('Enum_Value__c', values.get(2));   // Text(255)
                newRecordMap.put('Salesforce_Key__c', values.get(1));   // Text(255)
                newRecordMap.put('Mapping_Field__c', values.get(3));   // Text(255)
            Metadata_Create.updateAndDeployMetadata('Enum_Metadata__mdt', values.get(0), values.get(1), newRecordMap);
        }
    }

    public static void updateAndDeployMetadata(String metadataName, String metadataRecordName, String metadataRecordLabel, Map<String, Object> metadataFieldValues) {
        // Setup custom metadata to be created in the subscriber org.
        Metadata.CustomMetadata customMetadata =  new Metadata.CustomMetadata();
        customMetadata.fullName = metadataName+'.'+metadataRecordName;
        customMetadata.label = metadataRecordLabel;
    
        for(String fieldName : metadataFieldValues.keySet()) {
            Object fieldValue = metadataFieldValues.get(fieldName);
            Metadata.CustomMetadataValue customField = new Metadata.CustomMetadataValue();
            customField.field = fieldName;
            customField.value = fieldValue;
            customMetadata.values.add(customField);
        }
    
        Metadata.DeployContainer mdContainer = new Metadata.DeployContainer();
        mdContainer.addMetadata(customMetadata);
    
        // Setup deploy callback, Metadata_DeployCallback implements
        // the Metadata.DeployCallback interface (code for
        // this class not shown in this example)
        Metadata_DeployCallback callback = new Metadata_DeployCallback();
    
        // Enqueue custom metadata deployment
        Id deployRequestId = Test.isRunningTest() ? null : Metadata.Operations.enqueueDeployment(mdContainer, callback);
        System.debug(deployRequestId);
    }
}
@IsTest
private class BrightreeBillingHelper_ReOrderTest {
    @TestSetup
    private static void setupMethod() {
        Account acc = new Account(
            LastName = 'PatientName',
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Patient'),
            ZNumber__c = 'ZNUM1234',
            PersonBirthdate = Date.today(),
            PersonMailingCity = 'New York',
            PersonMailingState = 'NY',
            BrightreePTKey__c = '1234'
        );
        Account facility = new Account(
            Name = 'Parent',
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Facility')
        );
        insert new List<Account>{acc, facility};

        Contact con = new Contact(
            AccountId = facility.Id,
            FirstName = 'Physician',
            LastName = 'Physician'
        );
        insert con;

        insert new MemberPlan(
            PrimarySecondaryTertiary = 'Primary',
            Coverage_Sheet_Type__c = 'Medicare',
            Status = 'Active',
            MemberId = acc.Id
        );

        Case cas = new Case(
            AccountId = acc.Id,
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Case', 'Order'),
            Service_Type__c = 'HST',
            Status = 'Device Delivery',
            SpecificReasonforDenial__c = 'Same/similar;No coverage',
            WorkstationOrderID__c = '12345',
            WorkstationPatientID__c = '67890',
            MO_Start_Date__c = Date.today(),
            Estimated_Length_Of_Need__c = 10,
            Estimated_Length_Of_Need_Units__c = 'Days',
            Prescribing_Physician__c = con.Id
        );
        insert cas;

        CodeSet cSet = new CodeSet(
            Name = 'Test',
            Code = '1',
            MonitorServiceTypeId__c = '1',
            CodeSetUse__c = 'Procedure'
        );
        insert cSet;

        insert new PatientMedicalProcedure(
            Order__c = cas.Id,
            Code_Set__c = cSet.Id,
            Status = 'Unknown',
            PatientId = acc.Id
        );
    }

    @IsTest
    static void testReorder() {
        Case cas = [
            SELECT Id, MO_Start_Date__c, Estimated_Length_Of_Need__c, Estimated_Length_Of_Need_Units__c,
                Prescribing_Physician__r.Name
            FROM Case
        ];
        cas.Service_Type__c = 'HFMS';
        cas.Reorder_Status__c = 'Valid ReOrder Accepted';
        update cas;

        Map<String, Map<String, Object>> payloadsByEventType = getPayloadsByEventType();
        Map<String, Object> payload = payloadsByEventType.get('Send to Billing');
        List<Object> payorFieldsList = (List<Object>)payload.get('payorsField');
        Map<String, Object> payorsFields = (Map<String, Object>)payorFieldsList.get(0);

        Assert.areEqual(String.valueOf(cas.MO_Start_Date__c), payorsFields.get('MOStartDate'));
        Assert.areEqual(String.valueOf(cas.Estimated_Length_Of_Need__c), payorsFields.get('LengthofNeed'));
        Assert.areEqual(cas.Estimated_Length_Of_Need_Units__c, payorsFields.get('LengthofNeedUnits'));
        Assert.areEqual(cas.Prescribing_Physician__r.Name, payorsFields.get('PrescribingPhysician'));
    }

    private static Map<String, Map<String, Object>> getPayloadsByEventType() {
        Map<String, Map<String, Object>> payloadsByEventType = new Map<String, Map<String, Object>>();
        for (Error_Log__c log : [
            SELECT Event_Log__c, Entity_Name__c
            FROM Error_Log__c
            WHERE RecordType.DeveloperName = 'PlatformEventLogs'
            AND Entity_Name__c = :BrightreeBillingHelper_ReOrder.CLASS_NAME
        ]) {
            Map<String, Object> outerMap = (Map<String, Object>)((List<Object>)JSON.deserializeUntyped(log.Event_Log__c)).get(0);
            Map<String, Object> payload = (Map<String, Object>)JSON.deserializeUntyped((String)outerMap.get('ChangedFields__c'));
            payloadsByEventType.put((String)outerMap.get('Event_Type__c'), payload);
        }
        return payloadsByEventType;
    }
}
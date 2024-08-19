@IsTest
private class ProblemCodeTest {
    private static final String CDX_CODE = ProblemCodeService.PROBLEM_CODES.get('CDx_CCR').iterator().next();
    private static final String LV_CODE = ProblemCodeService.PROBLEM_CODES.get('LifeVest_CCR').iterator().next();

    @TestSetup
    private static void setupMethod() {
        Account acc = new Account(
            LastName = 'PatientName',
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Account', 'Patient'),
            ZNumber__c = 'ZNUM1234'
        );
        insert acc;

        insert new MemberPlan(
            PrimarySecondaryTertiary = 'Primary',
            Coverage_Sheet_Type__c = 'Medicare',
            Status = 'Active',
            MemberId = acc.Id
        );

        insert new Case(
            AccountId = acc.Id,
            RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Case', 'CDx_CCR')
        );
    }

    @IsTest
    static void testBehaviour() {
        Case cas = [SELECT Id, Is_this_a_complaint__c FROM Case];
        Assert.areNotEqual('Yes', cas.Is_this_a_complaint__c);

        Test.startTest();
        Problem_Code__c pCode = new Problem_Code__c(Case__c = cas.Id, Problem_Code__c = CDX_CODE);
        insert pCode;
        cas = [SELECT Id, Is_this_a_complaint__c FROM Case];
        Assert.areEqual('Yes', cas.Is_this_a_complaint__c);

        pCode.Problem_Code__c = LV_CODE;
        update pCode;
        cas = [SELECT Id, Is_this_a_complaint__c FROM Case];
        Assert.areEqual('No', cas.Is_this_a_complaint__c);

        cas.RecordTypeId = CT_RecordTypeHelper.getRTByDevName('Case', 'LifeVest_CCR');
        update cas;
        cas = [SELECT Id, Is_this_a_complaint__c FROM Case];
        Assert.areEqual('Yes', cas.Is_this_a_complaint__c);

        delete pCode;
        cas = [SELECT Id, Is_this_a_complaint__c FROM Case];
        Assert.areEqual('No', cas.Is_this_a_complaint__c);

        undelete pCode;
        cas = [SELECT Id, Is_this_a_complaint__c FROM Case];
        Assert.areEqual('Yes', cas.Is_this_a_complaint__c);

        cas.Is_this_a_complaint__c = 'No';
        try {
            update cas;
        } catch (Exception e) {
            Assert.isTrue(e.getMessage().contains(ProblemCodeService.VALIDATION_ERROR));
        }
        Test.stopTest();
    }
}
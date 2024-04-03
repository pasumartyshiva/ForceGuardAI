@IsTest
private class CT_GroupingRuleCreationCmpTest {

    @TestSetup
    static void setupTestData() {
        CT_Group__c accountGrouping = new CT_Group__c(
                Name = 'Test Account Group',
                CT_Object__c = 'Account',
                CT_Logic__c = '1 AND 2',
                CT_IsActive__c = true);
        insert accountGrouping;
        CT_GroupingRuleItem__c groupingRuleItem = new CT_GroupingRuleItem__c(
                CT_Field__c = 'Name',
                CT_Value__c = 'Test',
                CT_Operator__c = 'equals',
                CT_Group__c = accountGrouping.Id);
        insert groupingRuleItem;
    }

    @IsTest
    static void testGetGroupingRuleItemsAndSObjectInfo() {
        CT_Group__c grouping = [SELECT Id FROM CT_Group__c LIMIT 1];

        CT_Request request = new CT_Request();
        request.actionName = 'CT_GroupingRuleCreationCmpActionPackage.GetGroupingRuleItemsAndSObjectInfo';
        request.requestData = new Map<String, Object>{
                'recordId' => grouping.Id
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Assert.isTrue(response.isSuccess);
    }

    @IsTest
    static void testSaveGroupingRuleItemsAndSObjectInfo() {
        CT_Group__c grouping = [SELECT Id FROM CT_Group__c LIMIT 1];
        CT_FilterBuilderService.FiltersItemsWrapper filter = new CT_FilterBuilderService.FiltersItemsWrapper();
        filter.field = 'Name';
        filter.operator = 'contains';
        filter.value = 'Test';

        CT_Request request = new CT_Request();
        request.actionName = 'CT_GroupingRuleCreationCmpActionPackage.SaveGroupingRuleItemsAndSObjectInfo';
        request.requestData = new Map<String, Object>{
                'recordId' => grouping.Id,
                'filters' => new List<Object>{
                        filter
                },
                'filterLogic' => ''
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Assert.isTrue(response.isSuccess);

        grouping = [SELECT Id, CT_Logic__c FROM CT_Group__c WHERE Id = :grouping.Id];
        Assert.isNull(grouping.CT_Logic__c);
    }
}
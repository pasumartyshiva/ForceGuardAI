@IsTest
private class CT_FilterBuilderTest {

    private static CT_FilterBuilderService.FiltersItemsWrapper NAME_FILTER {
        get {
            CT_FilterBuilderService.FiltersItemsWrapper filter = new CT_FilterBuilderService.FiltersItemsWrapper();
            filter.field = 'Name';
            filter.operator = 'starts with';
            filter.value = 'Test name';
            filter.orderNumber = '1';
            return filter;
        }
        set;
    }

    private static CT_FilterBuilderService.FiltersItemsWrapper RECORD_TYPE_FILTER {
        get {
            CT_FilterBuilderService.FiltersItemsWrapper filter = new CT_FilterBuilderService.FiltersItemsWrapper();
            filter.field = 'RecordType.DeveloperName';
            filter.operator = 'equals';
            filter.value = 'Master';
            filter.orderNumber = '2';
            return filter;
        }
        set;
    }

    private static CT_FilterBuilderService.FiltersItemsWrapper TYPE_FILTER {
        get {
            CT_FilterBuilderService.FiltersItemsWrapper filter = new CT_FilterBuilderService.FiltersItemsWrapper();
            filter.field = 'Type';
            filter.operator = 'contains';
            filter.value = 'Customer';
            filter.orderNumber = '3';
            return filter;
        }
        set;
    }

    @IsTest
    static void testGetSObjectFieldsSelectOptions() {
        CT_Request request = new CT_Request();
        request.actionName = 'CT_FilterBuilderActionPackage.GetSObjectFieldsSelectOptions';
        request.requestData = new Map<String, Object>{
                'sObjectName' => 'Account'
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Map<String, Object> result = (Map<String, Object>) response.result;
        Assert.isTrue(result.containsKey('Name'));
    }

    @IsTest
    static void testGetSObjectFieldDescribe() {
        CT_Request request = new CT_Request();
        request.actionName = 'CT_FilterBuilderActionPackage.GetSObjectFieldDescribe';
        request.requestData = new Map<String, Object>{
                'sObjectName' => 'Account',
                'sObjField' => 'Name'
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(String.valueOf(response.result));
        Assert.areEqual(result.get('name'), 'Name');
    }

    @IsTest
    static void testValidateSObjectFilters() {
        CT_Request request = new CT_Request();
        List<CT_FilterBuilderService.FiltersItemsWrapper> filters = new List<CT_FilterBuilderService.FiltersItemsWrapper>{
                NAME_FILTER,
                RECORD_TYPE_FILTER,
                TYPE_FILTER
        };
        request.actionName = 'CT_FilterBuilderActionPackage.ValidateSObjectFilters';
        request.requestData = new Map<String, Object>{
                'sObjectName' => 'Account',
                'filterLogic' => '1 AND (2 OR 3)',
                'filters' => filters
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Assert.isNull(response.result);
    }

    @IsTest
    static void testGetSObjectFieldsDescribe() {
        CT_Request request = new CT_Request();
        request.actionName = 'CT_FilterBuilderActionPackage.GetSObjectFieldsDescribe';
        request.requestData = new Map<String, Object>{
                'sObjectName' => 'Account',
                'sObjFields' => new List<String>{'Name', 'RecordType.DeveloperName', 'Type'}
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        List<CT_FilterBuilderActionService.FieldDescribeWrapper> filterItems
                = (List<CT_FilterBuilderActionService.FieldDescribeWrapper>) JSON.deserialize(String.valueOf(response.result), List<CT_FilterBuilderActionService.FieldDescribeWrapper>.class);
        Assert.areEqual(filterItems[0].name, 'Name');
    }
}
@IsTest
private class CT_ObjectGroupPreviewTableTest {
    @TestSetup
    static void setupTestData() {
        CT_Group__c accountGrouping = new CT_Group__c(
                Name = 'Test Account Group',
                CT_Object__c = 'Account',
                CT_IsActive__c = true);
        insert accountGrouping;

        CT_GroupingRuleItem__c groupingRuleItem = new CT_GroupingRuleItem__c(
                CT_Field__c = 'Name',
                CT_Value__c = 'Test',
                CT_Operator__c = 'equals',
                CT_Group__c = accountGrouping.Id);
        insert groupingRuleItem;

        CT_Territory_Hierarchy__c hierarchy = new CT_Territory_Hierarchy__c(CT_Territory_Manager__c = UserInfo.getUserId());
        insert hierarchy;

        List<Account> accounts = TestUtils.prepareAccounts(20);
        for (Account acc : accounts) {
            acc.CT_Territory__c = hierarchy.Id;
        }
        insert accounts;

        List<CT_GroupMember__c> groupMembers = new List<CT_GroupMember__c>();
        for (Integer i = 0; i < 5; i++) {
            groupMembers.add(new CT_GroupMember__c(
                    CT_Group__c = accountGrouping.Id,
                    CT_Account__c = accounts[i].Id,
                    RecordTypeId = CT_GroupingSharingService.accountGroupMemberRT));
        }
        insert groupMembers;
    }

    @IsTest
    static void testGetTablePreviewSetting() {
        CT_Group__c grouping = [SELECT Id FROM CT_Group__c LIMIT 1];

        CT_Request request = new CT_Request();
        request.actionName = 'CT_ObjectGroupPreviewTableActionPackage.GetTablePreviewSetting';
        request.requestData = new Map<String, Object>{
                'recordId' => grouping.Id
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Assert.isTrue(response.isSuccess);

        Map<String, Object> result = (Map<String, Object>) response.result;
        Assert.isNotNull(result.get('availableColumns'));
        Assert.isNotNull(result.get('requiredColumns'));
        Assert.isNotNull(result.get('selectedColumns'));
    }

    @IsTest
    static void testSaveSelectedColumns() {
        CT_Group__c grouping = [SELECT Id FROM CT_Group__c LIMIT 1];

        CT_Request request = new CT_Request();
        request.actionName = 'CT_ObjectGroupPreviewTableActionPackage.SaveSelectedColumns';
        request.requestData = new Map<String, Object>{
                'recordId' => grouping.Id,
                'selectedColumns' => new List<String>{
                        'Name'
                }
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Assert.isTrue(response.isSuccess);

        grouping = [SELECT Id, CT_FieldsOnPreviewTable__c FROM CT_Group__c LIMIT 1];
        Assert.isNotNull(grouping.CT_FieldsOnPreviewTable__c);
    }

    @IsTest
    static void testSelectSObjectsByRuleItems() {
        CT_Group__c grouping = [SELECT Id FROM CT_Group__c LIMIT 1];
        List<CT_GroupMember__c> groupMembers = [SELECT Id, CT_Account__c FROM CT_GroupMember__c];
        List<Object> selectedRecordIds = new List<Id>(CT_GroupingSharingService.getIdsFromField(groupMembers, 'CT_Account__c'));

        CT_Request request = new CT_Request();
        request.actionName = 'CT_ObjectGroupPreviewTableActionPackage.SelectSObjectsByRuleItems';
        request.requestData = new Map<String, Object>{
                'recordId' => grouping.Id,
                'filters' => new List<Object>(),
                'filterLogic' => '',
                'sortOrder' => 'desc',
                'sortedBy' => 'Name',
                'selectedRecordIds' => selectedRecordIds,
                'selectedColumns' => new List<String>{
                        'Name'
                }
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Assert.isTrue(response.isSuccess);

        Map<String, Object> result = (Map<String, Object>) response.result;
        Assert.isNotNull(result.get('rows'));
        Assert.isNotNull(result.get('headerRows'));
        Assert.isNotNull(result.get('baseUrl'));
    }

    @IsTest
    static void testSelectSObjectInTerritoriesForCurrentUser() {
        CT_Group__c grouping = [SELECT Id FROM CT_Group__c LIMIT 1];
        List<CT_GroupMember__c> groupMembers = [SELECT Id, CT_Account__c FROM CT_GroupMember__c];
        List<Object> selectedRecordIds = new List<Id>(CT_GroupingSharingService.getIdsFromField(groupMembers, 'CT_Account__c'));

        CT_Request request = new CT_Request();
        request.actionName = 'CT_ObjectGroupPreviewTableActionPackage.SelectSObjectInTerritoriesForCurrentUser';
        request.requestData = new Map<String, Object>{
                'recordId' => grouping.Id,
                'sortOrder' => 'desc',
                'sortedBy' => 'Name',
                'selectedRecordIds' => selectedRecordIds,
                'selectedColumns' => new List<String>{
                        'Name'
                }
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Assert.isTrue(response.isSuccess);

        Map<String, Object> result = (Map<String, Object>) response.result;
        Assert.isNotNull(result.get('rows'));
        Assert.isNotNull(result.get('headerRows'));
        Assert.isNotNull(result.get('baseUrl'));
    }

    @IsTest
    static void testAddManualGroupMember() {
        CT_Group__c grouping = [SELECT Id FROM CT_Group__c LIMIT 1];
        Account account = [
                SELECT Id
                FROM Account
                WHERE Id NOT IN (
                        SELECT CT_Account__c
                        FROM CT_GroupMember__c
                )
                LIMIT 1
        ];

        CT_Request request = new CT_Request();
        request.actionName = 'CT_ObjectGroupPreviewTableActionPackage.AddManualGroupMember';
        request.requestData = new Map<String, Object>{
                'recordId' => grouping.Id,
                'sObjectIds' => new List<Object>{
                        account.Id
                }
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Assert.isTrue(response.isSuccess);

        CT_GroupMember__c member = [SELECT Id FROM CT_GroupMember__c WHERE CT_Account__c = :account.Id];
        Assert.isNotNull(member);
    }

    @IsTest
    static void testDeleteManualGroupMember() {
        CT_Group__c grouping = [SELECT Id FROM CT_Group__c LIMIT 1];
        Account account = [
                SELECT Id
                FROM Account
                WHERE Id IN (
                        SELECT CT_Account__c
                        FROM CT_GroupMember__c
                )
                LIMIT 1
        ];


        CT_Request request = new CT_Request();
        request.actionName = 'CT_ObjectGroupPreviewTableActionPackage.DeleteManualGroupMember';
        request.requestData = new Map<String, Object>{
                'recordId' => grouping.Id,
                'sObjectIds' => new List<Object>{
                        account.Id
                }
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Assert.isTrue(response.isSuccess);

        List<CT_GroupMember__c> members = [SELECT Id FROM CT_GroupMember__c WHERE CT_Account__c = :account.Id];
        Assert.isTrue(members.isEmpty());
    }

    @IsTest
    static void testRunGroupTerritoryCalculation() {
        CT_Group__c grouping = [SELECT Id FROM CT_Group__c LIMIT 1];

        CT_Request request = new CT_Request();
        request.actionName = 'CT_ObjectGroupPreviewTableActionPackage.RunGroupCalculation';
        request.requestData = new Map<String, Object>{
                'recordId' => grouping.Id,
                'isTerritorySelection' => true
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Assert.isTrue(response.isSuccess);

        List<AsyncApexJob> jobs = [SELECT Id FROM AsyncApexJob WHERE ApexClass.Name = 'CT_CalculateGroupMembersBatch'];
        Assert.isFalse(jobs.isEmpty());
    }

    @IsTest
    static void testRunGroupCalculation() {
        CT_Group__c grouping = [SELECT Id FROM CT_Group__c LIMIT 1];

        CT_Request request = new CT_Request();
        request.actionName = 'CT_ObjectGroupPreviewTableActionPackage.RunGroupCalculation';
        request.requestData = new Map<String, Object>{
                'recordId' => grouping.Id,
                'isTerritorySelection' => false
        };

        Test.startTest();
        CT_Response response = CT_ProxyController.performRequest(request);
        Test.stopTest();

        Assert.isNotNull(response);
        Assert.isTrue(response.isSuccess);

        List<AsyncApexJob> jobs = [SELECT Id FROM AsyncApexJob WHERE ApexClass.Name = 'CT_CalculateGroupMembersBatch'];
        Assert.isFalse(jobs.isEmpty());
    }
}
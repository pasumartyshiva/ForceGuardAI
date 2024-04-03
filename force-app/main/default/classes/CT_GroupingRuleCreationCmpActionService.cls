public without sharing class CT_GroupingRuleCreationCmpActionService {

    public static Map<String, Object> getGroupingRuleItemsAndSObjectInfo(Map<String, Object> requestData) {
        Id groupId = (Id) requestData.get('recordId');

        Map<String, Object> result = CT_ProxyController.getDefaultResponse();

        try {
            CT_Group__c grouping = getGroupingById(groupId);

            List<CT_FilterBuilderService.FiltersItemsWrapper> groupingRuleItems = getGroupingRuleItems(grouping.Grouping_Rule_Items__r);

            List<UserRecordAccess> groupShares = [
                    SELECT HasEditAccess, RecordId
                    FROM UserRecordAccess
                    WHERE UserId = :UserInfo.getUserId() AND RecordId = :groupId
            ];
            List<CT_GroupingFilterField__mdt> groupingFilterFields = [
                    SELECT Id, CT_FieldName__c, CT_FieldLabel__c, CT_FieldType__c, CT_InputType__c, CT_IsRelationField__c, CT_PicklistOptionsLabels__c, CT_PicklistOptionsValues__c
                    FROM CT_GroupingFilterField__mdt
                    WHERE CT_ObjectName__c = :grouping.CT_Object__c
            ];

            Map <String, String> definedFieldLabelByApiName = new Map<String, String>();
            for (CT_GroupingFilterField__mdt groupingFilterField : groupingFilterFields) {
                definedFieldLabelByApiName.put(groupingFilterField.CT_FieldName__c, groupingFilterField.CT_FieldLabel__c);
            }

            Map<String, CT_FilterBuilderActionService.FieldDescribeWrapper> definedFieldInfoWrappersByFieldApiName = new Map<String, CT_FilterBuilderActionService.FieldDescribeWrapper>();
            for (CT_GroupingFilterField__mdt groupingFilterField : groupingFilterFields) {
                if (groupingFilterField.CT_IsRelationField__c) {
                    CT_FilterBuilderActionService.FieldDescribeWrapper wrapper = new CT_FilterBuilderActionService.FieldDescribeWrapper();
                    wrapper.name = groupingFilterField.CT_FieldName__c;
                    wrapper.fieldType = groupingFilterField.CT_FieldType__c;
                    wrapper.picklistOptionsLabelByValues = generatePicklistOptionsLabelByValues(groupingFilterField);
                    wrapper.operatorOptions = new List<String>(CT_FilterBuilderActionService.typesOperatorsMap.get(wrapper.fieldType));
                    wrapper.inputType = groupingFilterField.CT_InputType__c;

                    definedFieldInfoWrappersByFieldApiName.put(wrapper.name, wrapper);
                }
            }

            List<CT_ObjectGroupingSetting__mdt> objectGroupingSettings = [
                    SELECT Id, CT_ShowOnlyDefinedFields__c
                    FROM CT_ObjectGroupingSetting__mdt
                    WHERE CT_ObjectName__c = :grouping.CT_Object__c
                    LIMIT 1
            ];
            Map<String, Object> resultData = new Map<String, Object>{
                    'groupInfo' => JSON.serialize(grouping),
                    'groupItems' => JSON.serialize(groupingRuleItems),
                    'isEditAccess' => groupShares[0].HasEditAccess,
                    'definedFieldLabelByApiName' => JSON.serialize(definedFieldLabelByApiName),
                    'definedFieldInfoWrappersByFieldApiName' => JSON.serialize(definedFieldInfoWrappersByFieldApiName),
                    'showOnlyDefinedFields' => JSON.serialize(objectGroupingSettings[0].CT_ShowOnlyDefinedFields__c)
            };

            result.put(CT_ProxyController.RESULT_LABEL, resultData);
            result.put(CT_ProxyController.IS_SUCCESS, true);
        } catch (Exception e) {
            result.put(CT_ProxyController.RESULT_MSG, e.getMessage());
        }
        return result;
    }

    public static Map<String, Object> saveGroupingRuleItemsAndSObjectInfo(Map<String, Object> requestData) {
        Id groupId = (Id) requestData.get('recordId');
        List<Object> filters = (List<Object>) requestData.get('filters');
        String filterLogic = (String) requestData.get('filterLogic');

        Map<String, Object> result = CT_ProxyController.getDefaultResponse();

        try {
            CT_Group__c grouping = new CT_Group__c(
                    Id = groupId,
                    CT_Logic__c = filterLogic);
            upsert grouping;

            delete [
                    SELECT CT_Value__c, CT_Operator__c, CT_Field__c, CT_OrderNumber__c
                    FROM CT_GroupingRuleItem__c
                    WHERE CT_Group__c = :grouping.Id
            ];

            List<CT_GroupingRuleItem__c> ruleItems = new List<CT_GroupingRuleItem__c>();
            for (Object filter : filters) {
                CT_FilterBuilderService.FiltersItemsWrapper filterWrapper = (CT_FilterBuilderService.FiltersItemsWrapper) JSON.deserialize(JSON.serialize(filter), CT_FilterBuilderService.FiltersItemsWrapper.class);
                ruleItems.add(new CT_GroupingRuleItem__c(
                        CT_Value__c = filterWrapper.value,
                        CT_Operator__c = filterWrapper.operator,
                        CT_Field__c = filterWrapper.field,
                        CT_OrderNumber__c = filterWrapper.orderNumber == null ? null : Integer.valueOf(filterWrapper.orderNumber),
                        CT_Group__c = grouping.Id
                ));
            }
            insert ruleItems;

            result.put(CT_ProxyController.IS_SUCCESS, true);
        } catch (Exception e) {
            result.put(CT_ProxyController.RESULT_MSG, e.getMessage());
        }
        return result;
    }

    private static CT_Group__c getGroupingById(Id groupId) {
        return (CT_Group__c) [
                SELECT Id, Name, CT_Object__c, CT_Logic__c, OwnerId
                        , (
                        SELECT Id, CT_Value__c, CT_Operator__c, CT_Field__c, CT_OrderNumber__c
                        FROM Grouping_Rule_Items__r
                )
                FROM CT_Group__c
                WHERE Id = :groupId
                WITH SECURITY_ENFORCED
                LIMIT 1
        ];
    }

    private static List<CT_FilterBuilderService.FiltersItemsWrapper> getGroupingRuleItems(List<CT_GroupingRuleItem__c> groupingRuleItems) {
        List<CT_FilterBuilderService.FiltersItemsWrapper> result = new List<CT_FilterBuilderService.FiltersItemsWrapper>();
        if (!groupingRuleItems.isEmpty()) {
            for (CT_GroupingRuleItem__c item : groupingRuleItems) {
                CT_FilterBuilderService.FiltersItemsWrapper wrapper = new CT_FilterBuilderService.FiltersItemsWrapper();
                wrapper.field = item.CT_Field__c;
                wrapper.operator = item.CT_Operator__c;
                wrapper.value = item.CT_Value__c;
                wrapper.orderNumber = String.valueOf(item.CT_OrderNumber__c);
                result.add(wrapper);
            }
        }
        return result;
    }

    private static Map<String, String> generatePicklistOptionsLabelByValues(CT_GroupingFilterField__mdt groupingFilterField) {
        Map<String, String> result = new Map<String, String>();
        if (String.isBlank(groupingFilterField.CT_PicklistOptionsValues__c) || String.isBlank(groupingFilterField.CT_PicklistOptionsLabels__c)) return result;

        List<String> optionsValues = new List<String>();
        for (String fieldApiName : groupingFilterField.CT_PicklistOptionsValues__c.split(';')) {
            optionsValues.add(fieldApiName.trim());
        }

        List<String> optionsLabels = new List<String>();
        for (String fieldApiName : groupingFilterField.CT_PicklistOptionsLabels__c.split(';')) {
            optionsLabels.add(fieldApiName.trim());
        }

        for (Integer i = 0; i < optionsValues.size(); i++) {
            result.put(optionsValues[i], optionsLabels[i]);
        }
        return result;
    }
}
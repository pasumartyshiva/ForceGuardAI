public with sharing class CT_ObjectGroupPreviewTableActionService {
    public static final Integer FIRST_CHUNK_SIZE = 25;

    @TestVisible
    private final static Map<String, String> columnTypeByFieldTypes = new Map<String, String>{
            'PICKLIST' => 'text',
            'STRING' => 'text',
            'TEXTAREA' => 'text',
            'PHONE' => 'phone',
            'EMAIL' => 'email',
            'URL' => 'url',
            'MULTIPICKLIST' => 'text',
            'BOOLEAN' => 'boolean',
            'ID' => 'text',
            'REFERENCE' => 'text',
            'DOUBLE' => 'number',
            'CURRENCY' => 'currency',
            'PERCENT' => 'percent',
            'DATE' => 'date',
            'DATETIME' => 'date',
            'ADDRESS' => 'text',
            'LOCATION' => 'location',

            'DEFAULT' => 'text'
    };

    public static Map<String, Object> getTablePreviewSetting(Map<String, Object> requestData) {
        Map<String, Object> result = CT_ProxyController.getDefaultResponse();

        Id groupingId = (Id) requestData.get('recordId');

        try {
            List<CT_Group__c> grouping = [
                    SELECT Id, CT_Object__c, CT_FieldsOnPreviewTable__c
                    FROM CT_Group__c
                    WHERE Id = :groupingId
            ];
            if (grouping.isEmpty()) return result;

            String selectedSObject = grouping[0].CT_Object__c;

            List<CT_ObjectGroupingSetting__mdt> defaultColumnsOnGroupPreviews = [
                    SELECT Id, CT_ObjectName__c, CT_DefaultColumns__c, CT_DefaultColumnLabels__c
                    FROM CT_ObjectGroupingSetting__mdt
                    WHERE CT_ObjectName__c = :selectedSObject
                    AND CT_ObjectName__c != NULL
                    LIMIT 1
            ];
            List<String> defaultColumnApiNames = new List<String>();
            for (String fieldApiName : defaultColumnsOnGroupPreviews[0].CT_DefaultColumns__c.split(';')) {
                defaultColumnApiNames.add(fieldApiName.trim());
            }

            List<String> defaultColumnLabels = new List<String>();
            for (String fieldLabel : defaultColumnsOnGroupPreviews[0].CT_DefaultColumnLabels__c.split(';')) {
                defaultColumnLabels.add(fieldLabel.trim());
            }

            Map<String, String> labelByFieldApiName = CT_FilterBuilderActionService.getFilterableFieldLabelByApiName(selectedSObject);
            labelByFieldApiName.remove('Id');
            for (Integer i = 0; i < defaultColumnApiNames.size(); i++) {
                labelByFieldApiName.put(defaultColumnApiNames[i], defaultColumnLabels[i]);
            }

            List<String> selectedColumns = String.isBlank(grouping[0].CT_FieldsOnPreviewTable__c) ? new List<String>() : grouping[0].CT_FieldsOnPreviewTable__c.split(';');

            Map<String, Object> resultData = new Map<String, Object>{
                    'availableColumns' => JSON.serialize(labelByFieldApiName),
                    'requiredColumns' => JSON.serialize(defaultColumnApiNames),
                    'selectedColumns' => JSON.serialize(selectedColumns)
            };

            result.put(CT_ProxyController.RESULT_LABEL, resultData);
            result.put(CT_ProxyController.IS_SUCCESS, true);
        } catch (Exception e) {
            result.put(CT_ProxyController.RESULT_MSG, e.getMessage());
        }
        return result;
    }

    public static Map<String, Object> saveSelectedColumns(Map<String, Object> requestData) {
        Map<String, Object> result = CT_ProxyController.getDefaultResponse();

        Id groupingId = (Id) requestData.get('recordId');
        List<Object> selectedColumns = requestData.containsKey('selectedColumns') ? (List<Object>) requestData.get('selectedColumns') : new List<Object>();

        try {
            update new CT_Group__c(Id = groupingId, CT_FieldsOnPreviewTable__c = String.join(selectedColumns, ';'));
            result.put(CT_ProxyController.IS_SUCCESS, true);
        } catch (Exception e) {
            result.put(CT_ProxyController.RESULT_MSG, e.getMessage());
        }
        return result;
    }

    public static Map<String, Object> selectSObjectByItems(Map<String, Object> requestData) {
        Map<String, Object> result = CT_ProxyController.getDefaultResponse();

        Id groupingId = (Id) requestData.get('recordId');
        List<Object> filters = (List<Object>) requestData.get('filters');
        String filterLogic = (String) requestData.get('filterLogic');
        String sortOrder = (String) requestData.get('sortOrder');
        String sortedBy = (String) requestData.get('sortedBy');
        List<Object> selectedRecordIds = requestData.containsKey('selectedRecordIds') ? (List<Object>) requestData.get('selectedRecordIds') : new List<Object>();
        List<Object> selectedColumns = requestData.containsKey('selectedColumns') ? (List<Object>) requestData.get('selectedColumns') : new List<Object>();

        try {
            List<CT_Group__c> grouping = [
                    SELECT Id, CT_Object__c, CT_FieldsOnPreviewTable__c
                    FROM CT_Group__c
                    WHERE Id = :groupingId
            ];
            if (grouping.isEmpty()) return result;

            String selectedSObject = grouping[0].CT_Object__c;

            Set<String> selectedObjIds = new Set<String>();
            for (Object Id : selectedRecordIds) {
                selectedObjIds.add(String.valueOf(Id));
            }

            List<TableSObjectHeaderItem> columnHeaders = generateColumnHeaders(
                    (selectedColumns.isEmpty() ? grouping[0].CT_FieldsOnPreviewTable__c : String.join(selectedColumns, ';'))
                    , selectedSObject);
            List<CT_FilterBuilderService.FiltersItemsWrapper> filterItems = parseFilterItems(filters);

            String defaultQuery = CT_FilterBuilderService.buildSObjectFilterSelectionQuery(selectedSObject, filterLogic, filterItems);
            defaultQuery = addColumnFieldToQuery(defaultQuery, columnHeaders);

            List<SObject> sObjectWithGroupMembers = Database.query(getQueryForSObjectWithGroupMembers(defaultQuery, selectedSObject, grouping[0], sortOrder, sortedBy, selectedObjIds));
            List<SObject> sObjects = getSObjectsWithoutGroupMembers(sObjectWithGroupMembers.size(), defaultQuery, selectedSObject, grouping[0], sortOrder, sortedBy, selectedObjIds);

            Map<Id, CT_GroupMember__c> membersBySObjectIds = getGroupMembersBySObjectIds(sObjectWithGroupMembers, grouping[0], selectedSObject);

            List<TableSObjectRow> rowWrappers = getRowWrappers(sObjectWithGroupMembers, columnHeaders, membersBySObjectIds);
            rowWrappers.addAll(getRowWrappers(sObjects, columnHeaders, membersBySObjectIds));

            Map<String, Object> resultData = new Map<String, Object>{
                    'rows' => JSON.serialize(rowWrappers),
                    'headerRows' => JSON.serialize(columnHeaders),
                    'baseUrl' => Url.getSalesforceBaseUrl().toExternalForm()
            };

            result.put(CT_ProxyController.RESULT_LABEL, resultData);
            result.put(CT_ProxyController.IS_SUCCESS, true);
        } catch (Exception e) {
            result.put(CT_ProxyController.RESULT_MSG, e.getMessage());
        }
        return result;
    }

    public static Map<String, Object> selectSObjectInTerritoriesForCurrentUser(Map<String, Object> requestData) {
        Map<String, Object> result = CT_ProxyController.getDefaultResponse();

        Id groupingId = (Id) requestData.get('recordId');
        String sortOrder = (String) requestData.get('sortOrder');
        String sortedBy = (String) requestData.get('sortedBy');
        List<Object> selectedRecordIds = requestData.containsKey('selectedRecordIds') ? (List<Object>) requestData.get('selectedRecordIds') : new List<Object>();
        List<Object> selectedColumns = requestData.containsKey('selectedColumns') ? (List<Object>) requestData.get('selectedColumns') : new List<Object>();

        try {
            List<CT_Group__c> grouping = [
                    SELECT Id, CT_Object__c, CT_FieldsOnPreviewTable__c
                    FROM CT_Group__c
                    WHERE Id = :groupingId
            ];
            if (grouping.isEmpty()) return result;

            String selectedSObject = grouping[0].CT_Object__c;

            Set<String> selectedObjIds = new Set<String>();
            for (Object Id : selectedRecordIds) {
                selectedObjIds.add(String.valueOf(Id));
            }

            List<TableSObjectHeaderItem> columnHeaders = generateColumnHeaders(
                    (selectedColumns.isEmpty() ? grouping[0].CT_FieldsOnPreviewTable__c : String.join(selectedColumns, ';'))
                    , selectedSObject);

            Id currentUserId = UserInfo.getUserId();

            List<Account> accounts = [
                    SELECT Id
                    FROM Account
                    WHERE CT_Territory__c IN (
                            SELECT Id
                            FROM CT_Territory_Hierarchy__c
                            WHERE CT_Zone_Manager__c = :currentUserId
                            OR CT_Area_Manager__c = :currentUserId
                            OR CT_Region_Manager__c = :currentUserId
                            OR CT_Territory_Manager__c = :currentUserId
                            OR CT_ATM_Name__c = :currentUserId
                    )
            ];
            Set<Id> accountIds = CT_GroupingSharingService.getIdsFromField(accounts, String.valueOf(Account.Id));

            String objectQuery = 'SELECT Id, Name FROM ' + selectedSObject;
            objectQuery = addColumnFieldToQuery(objectQuery, columnHeaders);
            objectQuery = addWhereTerritoryFilter(objectQuery, accountIds, selectedSObject);

            List<SObject> sObjectWithGroupMembers = Database.query(getQueryForSObjectWithGroupMembers(objectQuery, selectedSObject, grouping[0], sortOrder, sortedBy, selectedObjIds));
            List<SObject> sObjects = getSObjectsWithoutGroupMembers(sObjectWithGroupMembers.size(), objectQuery, selectedSObject, grouping[0], sortOrder, sortedBy, selectedObjIds);

            Map<Id, CT_GroupMember__c> membersBySObjectIds = getGroupMembersBySObjectIds(sObjectWithGroupMembers, grouping[0], selectedSObject);

            List<TableSObjectRow> rowWrappers = getRowWrappers(sObjectWithGroupMembers, columnHeaders, membersBySObjectIds);
            rowWrappers.addAll(getRowWrappers(sObjects, columnHeaders, membersBySObjectIds));

            Map<String, Object> resultData = new Map<String, Object>{
                    'rows' => JSON.serialize(rowWrappers),
                    'headerRows' => JSON.serialize(columnHeaders),
                    'baseUrl' => Url.getSalesforceBaseUrl().toExternalForm()
            };

            result.put(CT_ProxyController.RESULT_LABEL, resultData);
            result.put(CT_ProxyController.IS_SUCCESS, true);
        } catch (Exception e) {
            result.put(CT_ProxyController.RESULT_MSG, e.getMessage());
        }
        return result;
    }

    public static Map<String, Object> addManualGroupMember(Map<String, Object> requestData) {
        String groupingId = (String) requestData.get('recordId');
        List<Object> sObjectIds = (List<Object>) requestData.get('sObjectIds');

        List<CT_Group__c> grouping = [
                SELECT Id, CT_Object__c
                FROM CT_Group__c
                WHERE Id = :groupingId
        ];
        if (grouping.isEmpty()) {
            return new Map<String, Object>{
                    CT_ProxyController.IS_SUCCESS => false,
                    CT_ProxyController.RESULT_MSG => '',
                    CT_ProxyController.RESULT_LABEL => null
            };
        }

        String sObjectName = grouping[0].CT_Object__c;

        return saveNewManualGroupMembers(groupingId, sObjectIds, sObjectName);
    }

    public static Map<String, Object> deleteManualGroupMember(Map<String, Object> requestData) {
        String groupingId = (String) requestData.get('recordId');
        List<Object> sObjectIds = (List<Object>) requestData.get('sObjectIds');

        List<CT_Group__c> grouping = [
                SELECT Id, CT_Object__c
                FROM CT_Group__c
                WHERE Id = :groupingId
        ];
        if (grouping.isEmpty()) {
            return new Map<String, Object>{
                    CT_ProxyController.IS_SUCCESS => false,
                    CT_ProxyController.RESULT_MSG => '',
                    CT_ProxyController.RESULT_LABEL => null
            };
        }

        String sObjectName = grouping[0].CT_Object__c;

        return deleteManualGroupMembers(groupingId, sObjectIds, sObjectName);
    }

    public static Map<String, Object> runCalculation(Map<String, Object> requestData) {
        String groupId = (String) requestData.get('recordId');
        Boolean isTerritorySelection = (Boolean) requestData.get('isTerritorySelection');

        Map<String, Object> result = CT_ProxyController.getDefaultResponse();
        try {
            CT_Group__c grouping = CT_GroupProvider.getGroupWithRuleItemsById(groupId);

            if (grouping.CT_IsRunningAddAllCalculation__c == true || grouping.CT_CalculateCreateSharing__c == true || grouping.CT_CalculateDeleteSharing__c == true) {
                result.put(CT_ProxyController.IS_SUCCESS, false);
                result.put(CT_ProxyController.RESULT_MSG, 'Group is still calculating and cannot be recalculated until the process is done.');
            } else {
                grouping.CT_IsRunningAddAllCalculation__c = true;
                update grouping;

                String query;
                if (isTerritorySelection) {
                    Id currentUserId = UserInfo.getUserId();
                    List<Account> accounts = [
                            SELECT Id
                            FROM Account
                            WHERE CT_Territory__c IN (
                                    SELECT Id
                                    FROM CT_Territory_Hierarchy__c
                                    WHERE CT_Zone_Manager__c = :currentUserId
                                    OR CT_Area_Manager__c = :currentUserId
                                    OR CT_Region_Manager__c = :currentUserId
                                    OR CT_Territory_Manager__c = :currentUserId
                                    OR CT_ATM_Name__c = :currentUserId
                            )
                    ];
                    Set<Id> accountIds = CT_GroupingSharingService.getIdsFromField(accounts, String.valueOf(Account.Id));
                    query = 'SELECT Id, Name FROM ' + grouping.CT_Object__c;
                    query = addWhereTerritoryFilter(query, accountIds, grouping.CT_Object__c);
                } else {
                    query = getGroupSelectionQuery(grouping);
                }
                System.debug('Query: ' + query);
                Database.executeBatch(new CT_CalculateGroupMembersBatch(query, grouping), 200);

                result.put(CT_ProxyController.IS_SUCCESS, true);
                result.put(CT_ProxyController.RESULT_LABEL, 'Your group is sent for calculation. Please wait for a while until the process is done.');
            }
        } catch (Exception e) {
            result.put(CT_ProxyController.RESULT_MSG, e.getMessage());
        }
        return result;
    }

    private static List<TableSObjectHeaderItem> generateColumnHeaders(String columnApiNamesFromObj, String selectedSObject) {
        List<TableSObjectHeaderItem> columns = new List<TableSObjectHeaderItem>();

        SObject sObjectInstance = (SObject) Type.forName(selectedSObject).newInstance();
        Map<String, SObjectField> fieldsByLowerCase = sObjectInstance.getSObjectType().getDescribe().fields.getMap();

        List<CT_ObjectGroupingSetting__mdt> defaultColumnsOnGroupPreviews = [
                SELECT Id, CT_ObjectName__c, CT_DefaultColumns__c, CT_DefaultColumnLabels__c
                FROM CT_ObjectGroupingSetting__mdt
                WHERE CT_ObjectName__c = :selectedSObject
                AND CT_ObjectName__c != NULL
                LIMIT 1
        ];

        List<String> columnApiNames = defineColumnApiNames(defaultColumnsOnGroupPreviews, columnApiNamesFromObj);
        List<String> columnLabels = defineColumnLabels(defaultColumnsOnGroupPreviews, columnApiNames, fieldsByLowerCase);

        for (Integer i = 0; i < columnApiNames.size(); i++) {
            SObjectField sObjectField = fieldsByLowerCase.get(columnApiNames[0].toLowerCase());
            DescribeFieldResult fieldDescribe = sObjectField.getDescribe();
            String fieldType = String.valueOf(fieldDescribe.getType());

            columns.add(
                    new TableSObjectHeaderItem(
                            columnLabels[i]
                            , columnApiNames[i].replaceAll('\\.', '_')
                            , columnApiNames[i]
                            , (columnTypeByFieldTypes.containsKey(fieldType) ? columnTypeByFieldTypes.get(fieldType) : columnTypeByFieldTypes.get('DEFAULT'))
                            , true));
        }

        return columns;
    }

    private static List<String> defineColumnApiNames(List<CT_ObjectGroupingSetting__mdt> defaultColumnsOnGroupPreviews, String columnApiNamesFromObj) {
        List<String> fieldApiNames = new List<String>();
        if (!defaultColumnsOnGroupPreviews.isEmpty()
                && String.isNotBlank(defaultColumnsOnGroupPreviews[0].CT_DefaultColumns__c)
                && String.isNotBlank(defaultColumnsOnGroupPreviews[0].CT_DefaultColumnLabels__c)) {
            if (String.isBlank(columnApiNamesFromObj)) {
                for (String fieldApiName : defaultColumnsOnGroupPreviews[0].CT_DefaultColumns__c.split(';')) {
                    fieldApiNames.add(fieldApiName.trim());
                }
            } else {
                fieldApiNames.addAll(columnApiNamesFromObj.split(';'));
            }
        }
        return fieldApiNames;
    }

    private static List<String> defineColumnLabels(List<CT_ObjectGroupingSetting__mdt> defaultColumnsOnGroupPreviews, List<String> columnApiNames, Map<String, SObjectField> fieldsByLowerCase) {
        List<String> columnLabels = new List<String>();
        if (!defaultColumnsOnGroupPreviews.isEmpty()
                && String.isNotBlank(defaultColumnsOnGroupPreviews[0].CT_DefaultColumns__c)
                && String.isNotBlank(defaultColumnsOnGroupPreviews[0].CT_DefaultColumnLabels__c)) {

            List<String> defaultFieldApiNames = new List<String>();
            for (String fieldApiName : defaultColumnsOnGroupPreviews[0].CT_DefaultColumns__c.split(';')) {
                defaultFieldApiNames.add(fieldApiName.trim());
            }

            List<String> defaultFieldLabels = new List<String>();
            for (String fieldLabel : defaultColumnsOnGroupPreviews[0].CT_DefaultColumnLabels__c.split(';')) {
                defaultFieldLabels.add(fieldLabel.trim());
            }

            Set<String> defaultFields = new Set<String>(defaultFieldApiNames);

            for (String columnApiName : columnApiNames) {
                if (defaultFields.contains(columnApiName)) {
                    columnLabels.add(
                            defaultFieldLabels.get(
                                    defaultFieldApiNames.indexOf(columnApiName)));
                } else {
                    SObjectField sObjField = fieldsByLowerCase.get(columnApiName);
                    columnLabels.add(sObjField.getDescribe().label);
                }
            }
        }
        return columnLabels;
    }

    private static List<CT_FilterBuilderService.FiltersItemsWrapper> parseFilterItems(List<Object> filters) {
        List<CT_FilterBuilderService.FiltersItemsWrapper> filterItems = new List<CT_FilterBuilderService.FiltersItemsWrapper>();
        for (Object filter : filters) {
            CT_FilterBuilderService.FiltersItemsWrapper filterWrapper = (CT_FilterBuilderService.FiltersItemsWrapper) JSON.deserialize(JSON.serialize(filter), CT_FilterBuilderService.FiltersItemsWrapper.class);
            filterItems.add(filterWrapper);
        }
        return filterItems;
    }

    private static String addWhereTerritoryFilter(String objectQuery, Set<Id> accountIds, String selectedSObject) {
        if (selectedSObject == 'Account') {
            objectQuery += ' WHERE Id IN (\'' + String.join(new List<Id>(accountIds), '\',\'') + '\')';
        } else if (selectedSObject == 'Contact') {
            objectQuery += '' +
                    ' WHERE Id IN (' +
                    '        SELECT ContactId' +
                    '        FROM AccountContactRelation' +
                    '        WHERE AccountId IN (\'' + String.join(new List<Id>(accountIds), '\',\'') + '\')' +
                    ') ';
        }
        return objectQuery;
    }

    private static String getQueryForSObjectWithGroupMembers(String query, String selectedSObject, CT_Group__c grouping, String sortOrder, String sortedBy, Set<String> selectedObjIds) {
//        query += (query.containsIgnoreCase('WHERE')) ? ' AND ' : ' WHERE ';
        if (query.containsIgnoreCase('where')) {
            query = query.substring(0, query.indexOf('WHERE'));
        }
        query += ' WHERE ';


        query = addGroupMemberFilter(query, selectedSObject, grouping.Id, false);
        if (!selectedObjIds.isEmpty()) query += 'AND Id NOT IN (\'' + String.join(new List<String>(selectedObjIds), '\',\'') + '\')';
        query = addSortOrder(query, sortOrder, sortedBy);
        query = addLimit(query, FIRST_CHUNK_SIZE);
        return query;
    }

    private static List<SObject> getSObjectsWithoutGroupMembers(Integer sObjectWithGroupMembersSize, String query, String selectedSObject, CT_Group__c grouping, String sortOrder, String sortedBy, Set<String> selectedObjIds) {
        List<SObject> sObjects = new List<SObject>();
        if (sObjectWithGroupMembersSize < FIRST_CHUNK_SIZE) {
            query += (query.containsIgnoreCase('WHERE')) ? ' AND ' : ' WHERE ';
            query = addGroupMemberFilter(query, selectedSObject, grouping.Id, true);
            if (!selectedObjIds.isEmpty()) query += 'AND Id NOT IN (\'' + String.join(new List<String>(selectedObjIds), '\',\'') + '\')';
            query = addSortOrder(query, sortOrder, sortedBy);
            query = addLimit(query, FIRST_CHUNK_SIZE - sObjectWithGroupMembersSize);
            sObjects = Database.query(query);
        }
        return sObjects;
    }

    private static String addColumnFieldToQuery(String query, List<TableSObjectHeaderItem> columnHeaders) {
        List<String> columnApiNames = new List<String>();
        for (TableSObjectHeaderItem columnHeader : columnHeaders) {
            columnApiNames.add(columnHeader.fieldApiName);
        }

        query = query.replace(
                'Name FROM'
                , '' + String.join(columnApiNames, ',') + ' FROM'
        );
        System.debug(query);
        return query;
    }

    private static String addGroupMemberFilter(String query, String selectedSObject, String groupId, Boolean isExclusion) {
        String operator = isExclusion ? 'NOT IN' : 'IN';
        query += ' Id ' + operator + ' (SELECT ' + CT_GroupingSharingService.groupMemberSObjFieldIdBySObjectName.get(selectedSObject) + ' FROM CT_GroupMember__c WHERE CT_Group__c = \'' + groupId + '\')';
        return query;
    }

    private static String addSortOrder(String query, String sortOrder, String sortedBy) {
        if (String.isBlank(sortOrder) || String.isBlank(sortedBy)) {
            query += ' ORDER BY Name';
        } else {
            query += ' ORDER BY ' + sortedBy + ' ' + sortOrder;
        }

        if (sortOrder.trim().equalsIgnoreCase('desc')) {
            query += ' NULLS LAST';
        }
        System.debug(query);
        return query;
    }

    private static String addLimit(String query, Integer limitNumber) {
        return query + ' LIMIT ' + limitNumber;
    }

    private static Map<Id, CT_GroupMember__c> getGroupMembersBySObjectIds(List<SObject> sObjects, CT_Group__c grouping, String selectedSObject) {
        List<CT_GroupMember__c> members = CT_GroupMemberProvider.selectGroupMembersBySObjAndGroupId(
                CT_GroupingSharingService.getFieldValues(sObjects, 'Id')
                , grouping.Id);

        Map<Id, CT_GroupMember__c> membersBySObjectIds = new Map<Id, CT_GroupMember__c>();
        for (CT_GroupMember__c member : members) {
            Id sObjectId = (Id) member.get(CT_GroupingSharingService.groupMemberSObjFieldIdBySObjectName.get(selectedSObject));
            membersBySObjectIds.put(sObjectId, member);
        }
        return membersBySObjectIds;
    }

    private static List<TableSObjectRow> getRowWrappers(List<SObject> sObjects, List<TableSObjectHeaderItem> columnHeaders, Map<Id, CT_GroupMember__c> membersBySObjectIds) {
        List<TableSObjectRow> rowWrappers = new List<TableSObjectRow>();
        for (SObject sObj : sObjects) {
            Map<String, String> valuesByColumnApiNames = getValuesByColumnApiNames(columnHeaders, sObj);

            CT_GroupMember__c member = membersBySObjectIds.get(sObj.Id);
            Boolean isSelected = member != null && !member.CT_IsExclusion__c;
            Boolean isNotSelected = member == null;
            Boolean isExclusion = member != null && member.CT_IsExclusion__c;

            rowWrappers.add(new TableSObjectRow(
                    sObj.Id,
                    valuesByColumnApiNames,
                    isSelected,
                    isNotSelected,
                    isExclusion
            ));
        }
        return rowWrappers;
    }

    private static Map<String, String> getValuesByColumnApiNames(List<TableSObjectHeaderItem> columnHeaders, SObject sObj) {
        Map<String, String> valuesByColumnApiNames = new Map<String, String>();

        for (TableSObjectHeaderItem columnHeader : columnHeaders) {
            String fieldValue;
            if (columnHeader.fieldApiName.contains('.')) {
                List<String> relationObjs = columnHeader.fieldApiName.split('\\.');
                SObject relationObject = sObj.getSObject(relationObjs[0].remove('__r'));
                if (relationObject != null) {
                    for (Integer i = 1; i < relationObjs.size() - 1; i++) {
                        relationObject = relationObject.getSObject(relationObjs[i].remove('__r'));
                        if (relationObject == null) break;
                    }
                }
                fieldValue = relationObject != null ? String.valueOf(relationObject.get(relationObjs[relationObjs.size() - 1])) : null;
            } else {
                fieldValue = String.valueOf(sObj.get(columnHeader.fieldApiName));
            }
            valuesByColumnApiNames.put(columnHeader.fieldApiName, fieldValue);
        }
        return valuesByColumnApiNames;
    }

    private static Map<String, Object> saveNewManualGroupMembers(String groupingId, List<Object> sObjectIds, String sObjectName) {
        Map<String, Object> result = CT_ProxyController.getDefaultResponse();

        Set<String> sObjIdsToInsert = new Set<String>();
        for (Object sObjId : sObjectIds) {
            sObjIdsToInsert.add(String.valueOf(sObjId));
        }

        try {
            Map<Id, CT_GroupMember__c> existedGroupingMembersBySObjIds = new Map<Id, CT_GroupMember__c>();
            for (CT_GroupMember__c member : CT_GroupMemberProvider.selectGroupMembersBySObjAndGroupId(sObjIdsToInsert, groupingId)) {
                String sObjId = (String) member.get(CT_GroupingSharingService.groupMemberSObjFieldIdBySObjectName.get(sObjectName));
                if (sObjId != null) {
                    existedGroupingMembersBySObjIds.put(sObjId, member);
                }
            }

            List<CT_GroupMember__c> insertedGroupMembers = new List<CT_GroupMember__c>();
            if (!sObjIdsToInsert.isEmpty()) {
                for (String sObjId : sObjIdsToInsert) {
                    CT_GroupMember__c member;
                    if (!existedGroupingMembersBySObjIds.containsKey(sObjId)) {
                        member = new CT_GroupMember__c(
                                CT_Group__c = groupingId,
                                CT_IsManual__c = true,
                                RecordTypeId = CT_GroupingSharingService.groupMemberRTIdBySObjectName.get(sObjectName));
                        member.put(CT_GroupingSharingService.groupMemberSObjFieldIdBySObjectName.get(sObjectName), sObjId);
                        insertedGroupMembers.add(member);
                    }
                }
                insert insertedGroupMembers;
            }

            result.put(CT_ProxyController.RESULT_LABEL, 'Added GroupMember records ' + insertedGroupMembers.size() + '; ' + sObjectName + ' records send to recalculation: ' + insertedGroupMembers.size() + '.');
            result.put(CT_ProxyController.IS_SUCCESS, true);
        } catch (Exception e) {
            result.put(CT_ProxyController.RESULT_MSG, e.getMessage());
        }
        return result;
    }

    private static Map<String, Object> deleteManualGroupMembers(String groupingId, List<Object> sObjectIds, String sObjectName) {
        Map<String, Object> result = CT_ProxyController.getDefaultResponse();

        Set<String> sObjIdsToDelete = new Set<String>();
        for (Object sObjId : sObjectIds) {
            sObjIdsToDelete.add(String.valueOf(sObjId));
        }
        try {
            List<CT_GroupMember__c> membersToDelete = CT_GroupMemberProvider.selectGroupMembersBySObjAndGroupId(sObjIdsToDelete, groupingId);

            if (!membersToDelete.isEmpty()) {
                delete membersToDelete;
            }

            result.put(CT_ProxyController.RESULT_LABEL, 'Deleted records ' + membersToDelete.size() + '; ' + sObjectName + ' records send to recalculation: ' + membersToDelete.size() + '.');
            result.put(CT_ProxyController.IS_SUCCESS, true);
        } catch (Exception e) {
            result.put(CT_ProxyController.RESULT_MSG, e.getMessage());
        }
        return result;
    }

    private static String getGroupSelectionQuery(CT_Group__c grouping) {
        List<CT_FilterBuilderService.FiltersItemsWrapper> filterItems = new List<CT_FilterBuilderService.FiltersItemsWrapper>();
        for (CT_GroupingRuleItem__c item : grouping.Grouping_Rule_Items__r) {
            CT_FilterBuilderService.FiltersItemsWrapper filterItem = new CT_FilterBuilderService.FiltersItemsWrapper();
            filterItem.field = item.CT_Field__c;
            filterItem.operator = item.CT_Operator__c;
            filterItem.value = item.CT_Value__c;
            filterItems.add(filterItem);
        }
        String query = CT_FilterBuilderService.buildSObjectFilterSelectionQuery(grouping.CT_Object__c, grouping.CT_Logic__c, filterItems);
        return query;
    }

    public class TableSObjectHeaderItem {
        public String label;
        public String fieldName;
        public String fieldApiName;
        public String type;
        public Boolean sortable;
        public String cellAttributes = '{ alignment: "left" }';

        public TableSObjectHeaderItem(String label, String fieldName, String fieldApiName, String type, Boolean sortable) {
            this.label = label;
            this.fieldName = fieldName;
            this.fieldApiName = fieldApiName;
            this.type = type;
            this.sortable = sortable;
        }
    }

    public class TableSObjectRow {
        public Id id { get; set; }
        public Map<String, String> valueByColumnApiNames { get; set; }
        public Boolean isSelected { get; set; }
        public Boolean isNotSelected { get; set; }
        public Boolean isExclusion { get; set; }

        public TableSObjectRow(Id id, Map<String, String> valueByColumnApiNames, Boolean isSelected, Boolean isNotSelected, Boolean isExclusion) {
            this.id = id;
            this.valueByColumnApiNames = valueByColumnApiNames;
            this.isSelected = isSelected;
            this.isNotSelected = isNotSelected;
            this.isExclusion = isExclusion;
        }
    }
}
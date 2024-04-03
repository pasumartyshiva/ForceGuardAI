/**
 * @description       : Package Service class for Filter Builder
 * @author            : Anton Antoniuk
**/
public with sharing class CT_FilterBuilderActionService {

    public final static Map<String, Set<String>> typesOperatorsMap = new Map<String, Set<String>>{
            'PICKLIST' => new Set<String>{
                    'equals', 'not equal to', 'contains', 'does not contain'
            },
            'STRING' => new Set<String>{
                    'equals', 'not equal to', 'less than', 'greater than', 'less or equal', 'greater or equal', 'contains', 'does not contain', 'starts with', 'ends with'
            },
            'TEXTAREA' => new Set<String>{
                    'equals', 'not equal to', 'less than', 'greater than', 'less or equal', 'greater or equal', 'contains', 'does not contain', 'starts with', 'ends with'
            },
            'PHONE' => new Set<String>{
                    'equals', 'not equal to', 'less than', 'greater than', 'less or equal', 'greater or equal', 'contains', 'does not contain', 'starts with', 'ends with'
            },
            'EMAIL' => new Set<String>{
                    'equals', 'not equal to', 'less than', 'greater than', 'less or equal', 'greater or equal', 'contains', 'does not contain', 'starts with', 'ends with'
            },
            'URL' => new Set<String>{
                    'equals', 'not equal to', 'less than', 'greater than', 'less or equal', 'greater or equal', 'contains', 'does not contain', 'starts with', 'ends with'
            },
            'MULTIPICKLIST' => new Set<String>{
                    'equals', 'not equal to', 'includes', 'excludes'
            },
            'BOOLEAN' => new Set<String>{
                    'equals', 'not equal to'
            },
            'ID' => new Set<String>{
                    'equals', 'not equal to', 'less than', 'greater than', 'less or equal', 'greater or equal'
            },
            'REFERENCE' => new Set<String>{
                    'equals', 'not equal to'
            },
            'DOUBLE' => new Set<String>{
                    'equals', 'not equal to', 'less than', 'greater than', 'less or equal', 'greater or equal'
            },
            'CURRENCY' => new Set<String>{
                    'equals', 'not equal to', 'less than', 'greater than', 'less or equal', 'greater or equal'
            },
            'PERCENT' => new Set<String>{
                    'equals', 'not equal to', 'less than', 'greater than', 'less or equal', 'greater or equal'
            },
            'DATE' => new Set<String>{
                    'equals', 'not equal to', 'less than', 'greater than', 'less or equal', 'greater or equal'
            },
            'DATETIME' => new Set<String>{
                    'equals', 'not equal to', 'less than', 'greater than', 'less or equal', 'greater or equal'
            },
            'DEFAULT' => new Set<String>{
                    'equals', 'not equal to'
            }
    };

    private final static Set<String> notFilterableFieldTypes = new Set<String>{
            'ADDRESS',
            'LOCATION'
    };

    public static Map<String, String> getSObjectFieldsSelectOptions(Map<String, Object> requestData) {
        String sObjectName = (String) requestData.get('sObjectName');
        return getFilterableFieldLabelByApiName(sObjectName);
    }

    public static Map<String, String> getFilterableFieldLabelByApiName(String sObjectName) {
        Map<String, String> labelByApiName = new Map<String, String>();
        Map<String, SObjectField> fieldsByLowerCase = getSObjectFields(sObjectName);
        for (SObjectField field : fieldsByLowerCase.values()) {
            DescribeFieldResult fieldDescribe = field.getDescribe();
            String fieldType = String.valueOf(fieldDescribe.getType());

            if (fieldDescribe.isAccessible() && !notFilterableFieldTypes.contains(fieldType) && (fieldType != 'TEXTAREA' || fieldDescribe.getLength() <= 255)) {
                labelByApiName.put(fieldDescribe.name, fieldDescribe.label);
                if (fieldDescribe.getName() == 'RecordTypeId') {
                    labelByApiName.put('RecordType.DeveloperName', 'Record Type');
                }
            }
        }
        return labelByApiName;
    }

    public static String describeField(Map<String, Object> requestData) {
        String sObjectName = (String) requestData.get('sObjectName');
        String sObjField = (String) requestData.get('sObjField');
        FieldDescribeWrapper fieldDescribeWrapper = getFieldDescribeWrapper(sObjField, sObjectName);
        return JSON.serialize(fieldDescribeWrapper);
    }

    public static String describeFields(Map<String, Object> requestData) {
        String sObjectName = (String) requestData.get('sObjectName');
        List<Object> sObjFields = (List<Object>) requestData.get('sObjFields');
        List<FieldDescribeWrapper> fieldDescribeWrappers = new List<CT_FilterBuilderActionService.FieldDescribeWrapper>();
        for (Object sObjField : sObjFields) {
            fieldDescribeWrappers.add(getFieldDescribeWrapper(String.valueOf(sObjField), sObjectName));
        }
        return JSON.serialize(fieldDescribeWrappers);
    }

    public static String validateFilterItems(Map<String, Object> requestData) {
        String sObjectName = (String) requestData.get('sObjectName');
        String filterLogic = (String) requestData.get('filterLogic');
        List<Object> filtersInfo = (List<Object>) requestData.get('filters');
        System.debug('### sObjectName=' + sObjectName);
        System.debug('### filterLogic=' + filterLogic);
        System.debug('### filtersInfo=' + filtersInfo);
        List<CT_FilterBuilderService.FiltersItemsWrapper> filterItems = (List<CT_FilterBuilderService.FiltersItemsWrapper>) JSON.deserialize(JSON.serialize(filtersInfo), List<CT_FilterBuilderService.FiltersItemsWrapper>.class);
        String errorMsg;
        try {
            if (String.isNotBlank(filterLogic)) {
                for (String filterCount : filterLogic.split('(\\D+)')) {
                    if (String.isNotBlank(filterCount) && filterItems.size() < Integer.valueOf(filterCount)) {
                        throw new CT_FilterBuilderService.FilterBuilderException('Your filter logic has irrelevant row number.');
                    }
                }
            }

            CT_FilterBuilderService.buildSObjectFilter(sObjectName, filterLogic, filterItems);
        } catch (Exception e) {
            System.debug(e.getLineNumber() + e.getMessage());
            errorMsg = e.getMessage();
        }
        return errorMsg;
    }

    private static FieldDescribeWrapper getFieldDescribeWrapper(String sObjField, String sObjectName) {
        FieldDescribeWrapper fieldDescribeWrapper = new FieldDescribeWrapper();
        fieldDescribeWrapper.name = sObjField;
        if (sObjField == 'RecordType.DeveloperName') {
            fieldDescribeWrapper.fieldType = 'PICKLIST';
            fieldDescribeWrapper.inputType = fieldDescribeWrapper.fieldType.toLowerCase();
            fieldDescribeWrapper.picklistOptionsLabelByValues = new Map<String, String>();
            Map<String, String> rtDevNamesByNames = CT_FilterBuilderService.getSObjectAvailableTypes(sObjectName);
            for (String rtName : rtDevNamesByNames.keySet()) {
                if (rtName.equalsIgnoreCase('master')) continue;
                fieldDescribeWrapper.picklistOptionsLabelByValues.put(rtDevNamesByNames.get(rtName), rtName);
            }
        } else {
            String fieldName = getFieldName(sObjField);
            Schema.DescribeFieldResult fieldDescribe = getSObjectFields(sObjectName).get(fieldName.toLowerCase()).getDescribe();
            fieldDescribeWrapper.fieldType = String.valueOf(fieldDescribe.getType());
            fieldDescribeWrapper.inputType = 'text';
            if (fieldDescribeWrapper.fieldType == 'PICKLIST' || fieldDescribeWrapper.fieldType == 'MULTIPICKLIST') {
                fieldDescribeWrapper.inputType = fieldDescribeWrapper.fieldType.toLowerCase();
                fieldDescribeWrapper.picklistOptionsLabelByValues = new Map<String, String>();
                List<Schema.PicklistEntry> picklistEntries = fieldDescribe.getPicklistValues();
                for (Schema.PicklistEntry entry : picklistEntries) {
                    fieldDescribeWrapper.picklistOptionsLabelByValues.put(entry.getValue(), entry.getLabel());
                }
            }
            if (fieldDescribeWrapper.fieldType == 'DATE') {
                fieldDescribeWrapper.inputType = 'date';
            }
            if (fieldDescribeWrapper.fieldType == 'DATETIME') {
                fieldDescribeWrapper.inputType = 'datetime';
            }
        }
        fieldDescribeWrapper.operatorOptions = new List<String>();
        if (typesOperatorsMap.containsKey(fieldDescribeWrapper.fieldType)) {
            fieldDescribeWrapper.operatorOptions.addAll(typesOperatorsMap.get(fieldDescribeWrapper.fieldType));
        }
        return fieldDescribeWrapper;
    }

    public static String getFieldName(String field) {
        String strToReturn = '';
        List<String> strSplit = field.split('__r.');
        strToReturn = strSplit[strSplit.size() - 1];
        return strToReturn;
    }

    @TestVisible
    private static Map<String, Schema.SObjectField> getSObjectFields(String sObjectName) {
        SObject sObjectInstance = (SObject) Type.forName(sObjectName).newInstance();
        Map<String, SObjectField> fieldsByLowerCase = sObjectInstance.getSObjectType().getDescribe().fields.getMap();
        return fieldsByLowerCase;
    }

    public class FieldDescribeWrapper {
        public String name;
        public String fieldType;
        public Map<String, String> picklistOptionsLabelByValues;
        public List<String> operatorOptions;
        public String inputType;
    }
}
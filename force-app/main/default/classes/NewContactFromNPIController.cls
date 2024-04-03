public without sharing class NewContactFromNPIController {

    public static final String isSuccess = 'isSuccess';
    public static final String resultMsg = 'resultMsg';
    public static final String result = 'result';

    private static Map<String, Object> responseTemplate = new Map<String, Object>{
            isSuccess => false,
            resultMsg => '',
            result => null
    };

    @AuraEnabled
    public static Map<String, Object> createSObject(String recordTypeId, String sObjData) {
        Map<String, Object> response = responseTemplate.clone();

        Map<String, Object> sObjDataByFieldApiNames = (Map<String, Object>) JSON.deserializeUntyped(sObjData);

        Contact newContact = new Contact();
        for (String fieldApiName : sObjDataByFieldApiNames.keySet()) {
            newContact.put(fieldApiName, sObjDataByFieldApiNames.get(fieldApiName));
        }
        newContact.RecordTypeId = recordTypeId;

        Database.SaveResult saveResult = Database.insert(newContact, false);

        if (!saveResult.isSuccess()) {
            String errorMsg = '';
            List<Id> duplicateIds = new List<Id>();
            for (Database.Error error : saveResult.getErrors()) {
                errorMsg += error.getMessage() + '\n';

                if (error instanceof Database.DuplicateError) {
                    Datacloud.DuplicateResult duplicateResult = ((Database.DuplicateError) error).getDuplicateResult();
                    for (Datacloud.MatchResult matchResult : duplicateResult.getMatchResults()) {
                        for (Datacloud.MatchRecord matchRecord : matchResult.getMatchRecords()) {
                            duplicateIds.add(matchRecord.getRecord().Id);
                        }
                    }
                }
            }

            response.put(isSuccess, false);
            response.put(resultMsg, errorMsg.substring(0, errorMsg.length() - 1));
            response.put(result, new Map<String, Object>{
                    'duplicateIds' => duplicateIds
            });
        } else {
            response.put(isSuccess, true);
            response.put(resultMsg, 'New contact created');
            response.put(result, newContact.Id);
        }
        return response;
    }

    @AuraEnabled(Cacheable=true)
    public static Map<String, Object> getLayoutMarkup(String layout) {
        List<LayoutSectionWrapper> sectionWrappers = generateLayoutMarkups(layout);
        sectionWrappers.remove(sectionWrappers.size() - 1);
        sectionWrappers.remove(sectionWrappers.size() - 1);

        Map<String, FieldDescribeWrapper> fieldWrapperByApiName = getFieldWrapperByApiName(sectionWrappers);

        return new Map<String, Object>{
                'markup' => JSON.serialize(sectionWrappers),
                'fieldWrappers' => JSON.serialize(fieldWrapperByApiName)
        };
    }

    private static Map<String, FieldDescribeWrapper> getFieldWrapperByApiName(List<LayoutSectionWrapper> sectionWrappers) {
        Map<String, FieldDescribeWrapper> fieldWrapperByApiName = new Map<String, FieldDescribeWrapper>();

        Set<String> fieldApiNames = getFieldApiNames(sectionWrappers);
        if (fieldApiNames.contains('Name')) {
            fieldApiNames.add(String.valueOf(Contact.Salutation));
            fieldApiNames.add(String.valueOf(Contact.FirstName));
            fieldApiNames.add(String.valueOf(Contact.MiddleName));
            fieldApiNames.add(String.valueOf(Contact.LastName));
            fieldApiNames.add(String.valueOf(Contact.Suffix));
        }

        SObject sObjectInstance = (SObject) Type.forName('Contact').newInstance();
        Map<String, SObjectField> fieldsByLowerCase = sObjectInstance.getSObjectType().getDescribe().fields.getMap();

        for (SObjectField field : fieldsByLowerCase.values()) {
            if (fieldApiNames.contains(String.valueOf(field))) {
                DescribeFieldResult fieldDescribe = field.getDescribe();
                String fieldType = String.valueOf(fieldDescribe.getType());

                FieldDescribeWrapper wrapper = new FieldDescribeWrapper();
                if (fieldDescribe.name.endsWithIgnoreCase('__c')) {
                    wrapper.label = fieldDescribe.label;
                } else {
                    if (fieldDescribe.name == 'AccountId') {
                        wrapper.label = 'Account Name';
                    } else {
                        wrapper.label = fieldDescribe.getName();
                        if (!wrapper.label.substring(1).isAllLowerCase() && !wrapper.label.contains(' ')) {
                            List<String> replacement = wrapper.label.split('');
                            wrapper.label = replacement[0];
                            for (Integer i = 1; i < replacement.size(); i++) {
                                if (replacement[i].isAlpha() && replacement[i].isAllUpperCase()) {
                                    wrapper.label += ' ' + replacement[i];
                                } else {
                                    wrapper.label += replacement[i];
                                }
                            }
                        }
                    }
                }
                wrapper.apiName = fieldDescribe.name;
                wrapper.fieldType = fieldType;
                wrapper.inputType = fieldType;
                wrapper.isRequired = !fieldDescribe.isNillable() && wrapper.fieldType != 'BOOLEAN';

                if (wrapper.apiName == 'Name') {
                    wrapper.isComposedField = true;
                    wrapper.isRequired = true;
                    wrapper.childFields = new List<String>{
                            String.valueOf(Contact.Salutation),
                            String.valueOf(Contact.FirstName),
                            String.valueOf(Contact.MiddleName),
                            String.valueOf(Contact.LastName),
                            String.valueOf(Contact.Suffix)
                    };
                }
                if (wrapper.fieldType == 'PICKLIST' || wrapper.fieldType == 'MULTIPICKLIST') {
                    wrapper.picklistOptionsLabelByValues = new Map<String, String>();
                    List<Schema.PicklistEntry> picklistEntries = fieldDescribe.getPicklistValues();
                    for (Schema.PicklistEntry entry : picklistEntries) {
                        wrapper.picklistOptionsLabelByValues.put(entry.getValue(), entry.getLabel());
                    }
                }
                if (wrapper.fieldType == 'REFERENCE') {
                    wrapper.referenceData = new Map<String, String>();
                    wrapper.referenceData.put('relationObject', fieldDescribe.relationshipName);
                    if (wrapper.referenceData.get('relationObject') == 'Account') {
                        wrapper.referenceData.put('iconName', 'standard:account');
                    }

                    List<Schema.PicklistEntry> picklistEntries = fieldDescribe.getPicklistValues();
                    for (Schema.PicklistEntry entry : picklistEntries) {
                        wrapper.picklistOptionsLabelByValues.put(entry.getValue(), entry.getLabel());
                    }
                }
                fieldWrapperByApiName.put(wrapper.apiName, wrapper);
            }
        }
        return fieldWrapperByApiName;
    }

    public static List<LayoutSectionWrapper> generateLayoutMarkups(String layoutName) {
        List<Metadata.Metadata> layouts =
                Metadata.Operations.retrieve(Metadata.MetadataType.Layout,
                        new List<String>{
                                'Contact' + '-' + layoutName
                        });
        Metadata.Layout layoutMd = (Metadata.Layout) layouts.get(0);

        List<LayoutSectionWrapper> wrappers = new List<LayoutSectionWrapper>();
        for (Metadata.LayoutSection section : layoutMd.layoutSections) {
            LayoutSectionWrapper sectionWrapper = new LayoutSectionWrapper();
            sectionWrapper.label = section.label;
            sectionWrapper.isLabelHidden = section.label == 'Fields';
            sectionWrapper.fieldApiNamesByColumn = new List<List<String>>();
            for (Metadata.LayoutColumn column : section.layoutColumns) {
                List<String> fieldApiNames = new List<String>();
                if (column.layoutItems != null) {
                    for (Metadata.LayoutItem item : column.layoutItems) {
                        if (item.field == 'Contact_Record_Type__c') continue;
                        fieldApiNames.add(item.field);
                    }
                }
                sectionWrapper.fieldApiNamesByColumn.add(fieldApiNames);
            }
            wrappers.add(sectionWrapper);
        }
        return wrappers;
    }

    private static Set<String> getFieldApiNames(List<LayoutSectionWrapper> sectionWrappers) {
        Set<String> fieldApiNames = new Set<String>();
        for (LayoutSectionWrapper wrapper : sectionWrappers) {
            for (List<String> fieldsApiNames : wrapper.fieldApiNamesByColumn) {
                fieldApiNames.addAll(fieldsApiNames);
            }
        }
        return fieldApiNames;
    }

    public class LayoutSectionWrapper {
        public String label { get; set; }
        public Boolean isLabelHidden { get; set; }
        public List<List<String>> fieldApiNamesByColumn { get; set; }
    }

    public class FieldDescribeWrapper {
        public String apiName;
        public String label;
        public String fieldType;
        public Map<String, String> picklistOptionsLabelByValues;
        public String inputType;
        public Boolean viewOnly;
        public Boolean isRequired;
        public Boolean systemOnly;
        public Map<String, String> referenceData;
        public Boolean isComposedField;
        public List<String> childFields;
    }
}
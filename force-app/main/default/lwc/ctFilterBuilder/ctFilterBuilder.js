import {LightningElement, api, track} from 'lwc';
import {CtNotification} from 'c/ctUtil';
import ApexCalloutServiceSingleton from 'c/ctApexCalloutService'

export default class CtFilterBuilder extends LightningElement {
    @api parentObjId = '';
    @api showOnlyDefinedFields = false;
    @api isEditView = false;
    @track isLoading = false;

    _additionalFiltersByApiNames = {};
    _additionalFilterWrappersByApiNames = {};

    @track filterConditionItems = [];

    defaultValueForFieldPicklist = {label: '--None--', value: ''};
    @track picklistItems = [this.defaultValueForFieldPicklist];

    _sObjectName = '';
    initialFilters = [];
    filterLogic = '';
    @track isCustomFilterLogic = false;
    @track isRemovingItemsNotPossible = true;

    isTempDataLoading = false;
    filterItemsRangeCount = {min: 3, max: 25};
    operatorOptions = [
        {label: 'equals', value: 'equals'},
        {label: 'not equal to', value: 'not equal to'},
        {label: 'less than', value: 'less than'},
        {label: 'greater than', value: 'greater than'},
        {label: 'less or equal', value: 'less or equal'},
        {label: 'greater or equal', value: 'greater or equal'},
        {label: 'contains', value: 'contains'},
        {label: 'does not contain', value: 'does not contain'},
        {label: 'starts with', value: 'starts with'},
        {label: 'ends with', value: 'ends with'},
        {label: 'includes', value: 'includes'},
        {label: 'excludes', value: 'excludes'},
        {label: 'contains any', value: 'contains any'},
        {label: 'not contains any', value: 'not contains any'}
    ];

    get isNotEditView() {
        return !this.isEditView;
    }

    get sObjectName() {
        return this._sObjectName;
    }

    @api
    set sObjectName(sObjectName) {
        this.isLoading = true;
        this._sObjectName = sObjectName;
        if (!this.isTempDataLoading) {
            this.restoreFiltersAndOptionsDefaultData();
            this.restoreCustomFilterDefault();
        }
        this.initializeComponent();
        this.isTempDataLoading = false;
    }

    @api setDefinedFiltersByApiNames(value) {
        this._additionalFiltersByApiNames = value;
    }

    @api setDefinedFilterWrappersByApiNames(value) {
        this._additionalFilterWrappersByApiNames = JSON.parse(JSON.stringify(value));
    }

    @api
    refreshCmp(sObjectName) {
        this._sObjectName = sObjectName;
        this.restoreFiltersAndOptionsDefaultData();
        this.restoreCustomFilterDefault();
        this.initializeComponent();
    }

    @api getCurrentFilterConditionItemsAndDeleteInitial() {
        this.initialFilters = [];
        return {
            filters: this.filterConditionItems,
            filterLogic: (this.isCustomFilterLogic) ? this.filterLogic : ""
        };
    }

    @api validate() {
        this.isLoading = true;

        let filters = [];
        this.filterConditionItems.forEach(function (filter) {
            if (filter.field && filter.operator) filters.push({
                field: filter.field,
                operator: filter.operator,
                value: filter.value ? filter.value.toString() : filter.value,
                orderNumber: filter.orderNumber
            });
        });
        return new Promise((resolve, reject) => {
            ApexCalloutServiceSingleton.executeAction({
                actionName: 'CT_FilterBuilderActionPackage.ValidateSObjectFilters',
                requestData: {sObjectName: this.sObjectName, filterLogic: this.filterLogic, filters: filters}
            })
                .then(response => {
                    if (response.isSuccess) {
                        this.showNotification(CtNotification.TITLE.success, 'Validation success', CtNotification.TYPE.success);
                        resolve(response.isSuccess);
                    } else if (response.errorMessage) {
                        this.showNotification('', response.errorMessage, CtNotification.TYPE.error);
                        reject(response.isSuccess);
                    }
                })
                .catch(err => {
                    console.error(err);
                })
                .finally(() => {
                    this.isLoading = false;
                })
        });
    }

    @api setInitialItems(filters, filterLogic) {
        this.isTempDataLoading = true;
        this.initialFilters = filters;
        this.filterLogic = filterLogic;
        this.validateInitialItems();
        this.isCustomFilterLogic = !!(this.filterLogic);
    }

    initializeComponent() {
        if (!this.sObjectName) return;

        if (this.showOnlyDefinedFields) {
            this.picklistItems = this.generatePicklistFields(this._additionalFiltersByApiNames);
            this.generateFilterItems();
            this.isLoading = false;
        } else {
            this.getSObjectFilterableFields();
        }
    }

    getSObjectFilterableFields() {
        this.isLoading = true;
        ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_FilterBuilderActionPackage.GetSObjectFieldsSelectOptions',
            requestData: {sObjectName: this.sObjectName}
        })
            .then(response => {
                if (response.isSuccess) {
                    let sObjectFields = response.result;

                    this.addPreDefinedFields(sObjectFields);
                    this.picklistItems = this.generatePicklistFields(sObjectFields);
                    this.generateFilterItems();
                } else if (response.errorMessage) {
                    this.showNotification('', response.errorMessage, CtNotification.TYPE.error);
                }
            })
            .catch(err => {
                console.error(err);
                this.showNotification('', err, CtNotification.TYPE.error);
            })
            .finally(() => {
                this.isLoading = false;
            })
    }

    addPreDefinedFields(sObjectFields) {
        if (Object.keys(this._additionalFiltersByApiNames).length) {
            for (let key in this._additionalFiltersByApiNames) {
                sObjectFields[key] = this._additionalFiltersByApiNames[key];
            }
        }
    }

    generatePicklistFields(sObjectFields) {
        this.picklistItems = [this.defaultValueForFieldPicklist];
        let sObjectFieldsOptions = [];
        for (let key in sObjectFields) {
            sObjectFieldsOptions.push({label: sObjectFields[key], value: key});
        }
        sObjectFieldsOptions.sort(function (item1, item2) {
            return (item1.label < item2.label) ? -1 : 1;
        });
        let picklistItems = JSON.parse(JSON.stringify(this.picklistItems));
        sObjectFieldsOptions.forEach(function (field) {
            picklistItems.push(field);
        })
        return picklistItems;
    }

    generateFilterItems() {
        if (this.initialFilters.length) {
            this.filterConditionItems = [];
            for (let i = 0; i < this.initialFilters.length; i++) {
                this.filterConditionItems.push(this.initialFilters[i]);
            }
            this.loadFieldsDescribes();
            this.filterConditionItems[this.filterConditionItems.length - 1].isLast = true;
            if (this.filterConditionItems.length > 3) this.isRemovingItemsNotPossible = false;
        }
        this.initEmptySObjectFilterItems();
    }

    validateInitialItems() {
        let filters = this.initialFilters;
        let hasOrderingError = false;
        filters.forEach(function (item, index) {
            if (parseInt(item.orderNumber) !== index + 1) {
                hasOrderingError = true;
            }
        });

        if (hasOrderingError) {
            this.showNotification('', 'Error with Order Number in Rule Items.\nValid items was restored.', CtNotification.TYPE.error);

            // this.filterLogic = '';

            filters.forEach(function (item, index) {
                item.orderNumber = index + 1;
            });
            this.initialFilters = filters;
        }
    }

    loadFieldsDescribes() {
        this.isLoading = true;
        let sObjectFields = [];
        let additionalFilterWrappersByApiNames = this._additionalFilterWrappersByApiNames;
        this.initialFilters.forEach(function (filter) {
            if (filter.field && !additionalFilterWrappersByApiNames[filter.field]) sObjectFields.push(filter.field);
        })

        ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_FilterBuilderActionPackage.GetSObjectFieldsDescribe',
            requestData: {sObjectName: this.sObjectName, sObjFields: sObjectFields}
        })
            .then(response => {
                if (response.isSuccess) {
                    let retrievedFieldDescribes = JSON.parse(response.result);
                    let fieldDescribes = [];
                    this.filterConditionItems.forEach(function (item) {
                        if (item.field) {
                            let retrievedDescribe = retrievedFieldDescribes.find(describe => describe.name === item.field);
                            if (!retrievedDescribe) retrievedDescribe = additionalFilterWrappersByApiNames[item.field];
                            fieldDescribes.push(retrievedDescribe);
                        }
                    })
                    for (let i = 0; i < fieldDescribes.length; i++) {
                        this.populateFieldDescribe(fieldDescribes[i], i + 1);
                    }
                } else if (response.errorMessage) {
                    this.showNotification('', response.errorMessage, CtNotification.TYPE.error);
                }
            })
            .catch(err => {
                console.error(err);
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    initEmptySObjectFilterItems() {
        for (let i = this.filterConditionItems.length; i < this.filterItemsRangeCount.min; i++) {
            this.addFilterItem(undefined, i);
        }
    }

    addFilterItem(item, index) {
        if (this.filterConditionItems.length) this.filterConditionItems[this.filterConditionItems.length - 1].isLast = false;
        this.filterConditionItems.push({
            field: item ? item.field : '',
            operator: item ? item.operator : 'equals',
            value: item ? item.value : '',
            valueLabel: '',
            inputType: {
                text: true,
                picklist: false,
                multipicklist: false,
                date: false,
                datetime: false
            },
            operatorOptions: this.operatorOptions,
            picklistItems: this.picklistItems,
            picklistOptionsLabelByValues: [],
            orderNumber: index + 1,
            isLast: true
        });
    }

    restoreFiltersAndOptionsDefaultData() {
        this.filterConditionItems = [];
        this.picklistItems = [this.defaultValueForFieldPicklist];
    }

    restoreCustomFilterDefault() {
        this.filterConditionItems = [];
        this.picklistItems = [this.defaultValueForFieldPicklist];
        this.filterLogic = '';
        this.isCustomFilterLogic = false;
    }

    onItemFieldValueChange(event) {
        this.isLoading = true;
        let sObjectField = event.target.value;
        let filterIndex = event.currentTarget.dataset.id;
        if (!sObjectField) {
            this.restoreFilterConditionItem(filterIndex);
            this.isLoading = false;
            return;
        }

        this.filterConditionItems[filterIndex - 1].value = '';
        this.filterConditionItems[filterIndex - 1].valueLabel = '';
        this.filterConditionItems[filterIndex - 1].field = sObjectField;

        if (this._additionalFilterWrappersByApiNames[sObjectField]) {
            this.populateFieldDescribe(this._additionalFilterWrappersByApiNames[sObjectField], filterIndex);
            this.isLoading = false;
        } else {
            ApexCalloutServiceSingleton.executeAction({
                actionName: 'CT_FilterBuilderActionPackage.GetSObjectFieldDescribe',
                requestData: {sObjectName: this.sObjectName, sObjField: sObjectField}
            })
                .then(response => {
                    if (response.isSuccess) {
                        let fieldDescribe = JSON.parse(response.result);

                        this.populateFieldDescribe(fieldDescribe, filterIndex);
                    } else if (response.errorMessage) {
                        this.showNotification('', response.errorMessage, CtNotification.TYPE.error);
                    }
                })
                .catch(err => {
                    console.error(err);
                })
                .finally(() => {
                    this.isLoading = false;
                });
        }
    }

    handleOperatorSelect(event) {
        let filterIndex = event.currentTarget.dataset.id;
        this.filterConditionItems[filterIndex - 1].operator = event.target.value;
    }

    restoreFilterConditionItem(filterIndex) {
        this.filterConditionItems[filterIndex - 1].field = '';
        this.filterConditionItems[filterIndex - 1].operator = 'equals';
        this.filterConditionItems[filterIndex - 1].value = '';
        this.filterConditionItems[filterIndex - 1].valueLabel = '';
        this.filterConditionItems[filterIndex - 1].inputType = {text: true};
        this.filterConditionItems[filterIndex - 1].operatorOptions = this.operatorOptions;
        this.filterConditionItems[filterIndex - 1].picklistOptionsLabelByValues = [];
    }

    populateFieldDescribe(fieldDescribe, filterIndex) {
        let options = [];
        fieldDescribe.operatorOptions.forEach(function (item) {
            options.push({value: item, label: item});
        });
        this.filterConditionItems[filterIndex - 1].operatorOptions = options;

        for (let key in this.filterConditionItems[filterIndex - 1].inputType) {
            this.filterConditionItems[filterIndex - 1].inputType[key] = false;
        }
        this.filterConditionItems[filterIndex - 1].inputType[fieldDescribe.inputType] = true;

        this.filterConditionItems[filterIndex - 1].picklistOptionsLabelByValues = [];
        for (let key in fieldDescribe.picklistOptionsLabelByValues) {
            this.filterConditionItems[filterIndex - 1].picklistOptionsLabelByValues.push({
                value: key,
                label: fieldDescribe.picklistOptionsLabelByValues[key]
            });
        }
        if (fieldDescribe.inputType === 'multipicklist') {
            this.filterConditionItems[filterIndex - 1].value = this.filterConditionItems[filterIndex - 1].value.split(',');
            this.shareMultipicklistValueLabels(JSON.parse(JSON.stringify(this.filterConditionItems[filterIndex - 1])), filterIndex);
        }
    }

    handleValueChange(event) {
        let filterIndex = event.currentTarget.dataset.id;
        this.filterConditionItems[filterIndex - 1].value = event.target.value;
    }

    addMultiSelectValue(event) {
        let filterIndex = event.currentTarget.dataset.id;
        this.filterConditionItems[filterIndex - 1].value = event.target.value;

        this.shareMultipicklistValueLabels(JSON.parse(JSON.stringify(this.filterConditionItems[filterIndex - 1])), filterIndex);
    }

    shareMultipicklistValueLabels(conditionItem, filterIndex) {
        conditionItem.valueLabel = '';
        conditionItem.value.forEach(function (item) {
            let option = conditionItem.picklistOptionsLabelByValues.find(option => option.value === item);
            if (option) {
                if (conditionItem.valueLabel) conditionItem.valueLabel += ';';
                conditionItem.valueLabel += option.label;
            }
        });
        this.filterConditionItems[filterIndex - 1].valueLabel = conditionItem.valueLabel;
    }

    addItem() {
        this.addFilterItem(undefined, this.filterConditionItems.length);
        if (this.filterConditionItems.length > 3) this.isRemovingItemsNotPossible = false;
    }

    removeItem() {
        this.filterConditionItems.splice(this.filterConditionItems.length - 1, 1);
        if (this.filterConditionItems.length) this.filterConditionItems[this.filterConditionItems.length - 1].isLast = true;
        if (this.filterConditionItems.length === 3) this.isRemovingItemsNotPossible = true;
    }

    handleCustomLogicToggle(event) {
        this.isCustomFilterLogic = !this.isCustomFilterLogic;
    }

    saveCustomLogic(event) {
        this.filterLogic = event.target.value;
    }

    handleModalClose() {
        this.hideMultiselectModal();
    }

    hideMultiselectModal() {
        const customModal = this.template.querySelector('c-ct-custom-modal');
        if (customModal) {
            customModal.hideModal();
        }
    }

    showMultiselectModal(event) {
        const customModal = this.template.querySelector('c-ct-custom-modal');
        if (customModal) {
            customModal.showModal();
        }
    }

    showNotification(title, message, variant) {
        const customToast = this.template.querySelector('c-ct-custom-toast');
        if (customToast) {
            customToast.showCustomNotice(title, message, variant);
        }
    }

    hideNotification() {
        const customToast = this.template.querySelector('c-ct-custom-toast');
        if (customToast) {
            customToast.closeToast();
        }
    }
}
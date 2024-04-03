import {api, LightningElement, track} from 'lwc';
import {CtNotification} from 'c/ctUtil';
import {NavigationMixin} from 'lightning/navigation';
import {labels} from './labels'
import ApexCalloutServiceSingleton from 'c/ctApexCalloutService'

export default class CtGroupingRuleItemsCreationCmp extends NavigationMixin(LightningElement) {

    @api recordId;
    @track isLoading = false;
    @track isEditing = false;
    @track showOnlyDefinedFields = false;

    @track showSelectorTable = false;
    @track isEditAccess = false;

    @track labels = labels;

    recordSObject;

    filters = [];
    @track currentFilters = [];

    filterLogic = '';
    @track currentFilterLogic = '';

    currentTab;

    tempData = {};

    get tableButtonLabel() {
        return this.showSelectorTable ? 'Hide filtered records' : 'Show filtered records';
    }

    connectedCallback() {
        this.initializeComponent();
    }

    initializeComponent() {
        this.isLoading = true;

        ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_GroupingRuleCreationCmpActionPackage.GetGroupingRuleItemsAndSObjectInfo',
            requestData: {recordId: this.recordId}
        })
            .then(response => {
                if (response.isSuccess) {
                    this.setComponentData(response);
                } else if (response.errorMessage) {
                    this.showNotification('', response.errorMessage, CtNotification.TYPE.error);
                }
            })
            .catch(err => {
                console.error(err);
            })
            .finally(() => {
                this.isLoading = false;
            })
    }

    setComponentData(response) {
        let groupInfo = JSON.parse(response.result.groupInfo);
        let groupItems = JSON.parse(response.result.groupItems);
        this.isEditAccess = response.result.isEditAccess;
        let definedFieldLabelByApiName = JSON.parse(response.result.definedFieldLabelByApiName);
        let definedFieldInfoWrappersByFieldApiName = JSON.parse(response.result.definedFieldInfoWrappersByFieldApiName);
        this.showOnlyDefinedFields = JSON.parse(response.result.showOnlyDefinedFields);

        this.currentTab = groupInfo.CT_Object__c ? groupInfo.CT_Object__c : 'Account';
        this.recordSObject = groupInfo.CT_Object__c ? groupInfo.CT_Object__c : 'Account';

        const filterBuilder = this.template.querySelector('c-ct-filter-builder');
        filterBuilder.showOnlyDefinedFields = this.showOnlyDefinedFields;
        filterBuilder.setDefinedFiltersByApiNames(definedFieldLabelByApiName);
        filterBuilder.setDefinedFilterWrappersByApiNames(definedFieldInfoWrappersByFieldApiName);

        if (groupItems.length) {
            groupItems.sort(function (item1, item2) {
                return item1.orderNumber - item2.orderNumber;
            });
            let filters = [];
            groupItems.forEach(function (item, index) {
                filters.push({
                    field: item.field,
                    operator: item.operator,
                    value: item.value,
                    valueLabel: '',
                    inputType: {
                        text: true,
                        picklist: false,
                        multipicklist: false,
                        date: false,
                        datetime: false
                    },
                    operatorOptions: [],
                    picklistItems: [],
                    picklistOptionsLabelByValues: [],
                    orderNumber: item.orderNumber ? item.orderNumber : index + 1
                });
            });
            this.filters = filters;
            this.filterLogic = groupInfo.CT_Logic__c;

            filterBuilder.setInitialItems(this.filters, this.filterLogic);
        }
    }

    openEditMode() {
        this.isEditing = true;
    }

    cancelEditing() {
        this.isLoading = true;
        this.isEditing = false;
        this.recordSObject = undefined;
        this.filters = [];
        this.currentFilters = [];
        this.filterLogic = '';
        this.currentFilterLogic = '';
        this.currentTab = undefined;
        this.tempData = {};

        this.showSelectorTable = false;

        this.initializeComponent();

        const filterBuilder = this.template.querySelector('c-ct-filter-builder');
        filterBuilder.refreshCmp(this.recordSObject);
        this.isLoading = false;
    }

    saveGrouping() {
        this.isLoading = true;

        const filterBuilder = this.template.querySelector('c-ct-filter-builder');

        return new Promise(() => {
            filterBuilder.validate()
                .then(response => {
                    if (!response) return;

                    let filtersData = filterBuilder.getCurrentFilterConditionItemsAndDeleteInitial();

                    let filters = this.generateFilters(filtersData);

                    ApexCalloutServiceSingleton.executeAction({
                        actionName: 'CT_GroupingRuleCreationCmpActionPackage.SaveGroupingRuleItemsAndSObjectInfo',
                        requestData: {
                            recordId: this.recordId,
                            selectedSObject: this.currentTab,
                            filters: filters,
                            filterLogic: filtersData.filterLogic
                        }
                    })
                        .then(response => {
                            if (response.isSuccess) {
                                this.showNotification(CtNotification.TITLE.success, 'Records upserted', CtNotification.TYPE.success);
                                this[NavigationMixin.Navigate]({
                                    type: 'standard__recordPage',
                                    attributes: {
                                        recordId: this.recordId,
                                        objectApiName: this.currentTab,
                                        actionName: 'view'
                                    },
                                });
                            } else if (response.errorMessage) {
                                this.showNotification('', response.errorMessage, CtNotification.TYPE.error);
                                if (this.tempData[this.currentTab]) {
                                    let tempData = this.tempData[this.currentTab];
                                    filterBuilder.setInitialItems(tempData.filters, tempData.filterLogic);
                                }
                            }
                        })
                        .catch(err => {
                            console.error(err);
                            this.showNotification('', err, CtNotification.TYPE.error);
                            this.cancelEditing();
                        })
                        .finally(() => {
                            this.isLoading = false;
                        })
                })
                .finally(() => {
                    this.isLoading = false;
                });
        });
    }

    generateFilters(filtersData) {
        let filters = [];
        filtersData.filters.forEach(function (filter) {
            if (filter.field && filter.operator) filters.push({
                field: filter.field,
                operator: filter.operator,
                value: filter.value ? filter.value.toString() : filter.value,
                orderNumber: filter.orderNumber
            });
        });
        return filters;
    }

    handleShowRecordTable() {
        const filterBuilder = this.template.querySelector('c-ct-filter-builder');

        if (this.showSelectorTable) {
            this.showSelectorTable = !this.showSelectorTable;
        } else {
            this.isLoading = true;
            filterBuilder.validate()
                .then(response => {
                    if (!response) return;
                    let filtersData = filterBuilder.getCurrentFilterConditionItemsAndDeleteInitial();
                    this.currentFilters = this.generateFilters(filtersData);
                    this.currentFilterLogic = filtersData.filterLogic;

                    this.showSelectorTable = !this.showSelectorTable;
                })
                .finally(() => {
                    this.isLoading = false;
                });
        }
    }

    validateFiltersAndUpdateFilters() {
        const filterBuilder = this.template.querySelector('c-ct-filter-builder');

        this.isLoading = true;
        filterBuilder.validate()
            .then(response => {
                if (!response) return;
                let filtersData = filterBuilder.getCurrentFilterConditionItemsAndDeleteInitial();
                this.currentFilters = this.generateFilters(filtersData);
                this.currentFilterLogic = filtersData.filterLogic;

                const previewTable = this.template.querySelector('c-ct-object-group-preview-table');

                previewTable.selectSObjects();
            })
            .finally(() => {
                this.isLoading = false;
            });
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
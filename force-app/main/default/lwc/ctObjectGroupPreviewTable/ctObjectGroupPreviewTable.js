import {api, LightningElement, track} from 'lwc';
import {CtNotification} from 'c/ctUtil';
import {labels} from './labels'
import ApexCalloutServiceSingleton from 'c/ctApexCalloutService'

export default class CtObjectGroupPreviewTable extends LightningElement {
    @api recordId;
    @api filters = [];
    @api filterLogic = '';
    @api isEditing = false;
    @api isValidationRequired = false;
    @api isEditAccess = false;
    @api isTerritorySelection = false;

    @track isLoading = false;
    @track labels = labels;

    isInitLoading = false;

    _baseTableHeaders = [];
    _baseSelectedSObjects = [];

    @track generatedColumnHeaders = [];
    @track generatedTableData = [];

    baseUrl = '';

    sortDirection = 'asc';
    sortedBy = '';

    loadMoreStatus;

    selectColumnsSettingTitle = 'Select Columns to show';
    availableColumns = [];
    requiredColumns = [];
    selectedColumns = [];

    selectAllStatusInfo = labels.selectAllBaseStatus;

    get showSelectAll() {
        return !this.isEditing && this.isEditAccess && this.generatedTableData.length && (this.isTerritorySelection || this.filters.length);
    }

    set baseTableHeaders(value) {
        this._baseTableHeaders = value;

        let generatedColumnHeaders = [];
        if (this.isEditAccess) {
            generatedColumnHeaders.push({
                type: 'button-icon',
                label: labels.AddRemoveColumnHeader,
                fixedWidth: 96,
                typeAttributes: {
                    alternativeText: {fieldName: 'dynamicIconText'},
                    class: 'slds-align_absolute-center',
                    disabled: false,
                    iconName: {fieldName: 'dynamicIcon'},
                    title: {fieldName: 'dynamicIconTitle'},
                    variant: 'bare',
                    name: 'editMember'
                }
            });
        }
        generatedColumnHeaders.push({
            type: 'button-icon',
            label: labels.OpenLabel,
            fixedWidth: 50,
            typeAttributes: {
                alternativeText: labels.OpenLabel,
                class: 'slds-align_absolute-center',
                disabled: false,
                iconName: 'utility:new_window',
                title: labels.OpenLabel,
                variant: 'bare',
                name: 'openRecord'
            }
        });

        value.forEach(function (item) {
            generatedColumnHeaders.push(item);
        });
        this.generatedColumnHeaders = generatedColumnHeaders;
    }

    set baseSelectedSObjects(value) {
        this._baseSelectedSObjects = value;

        let baseTableHeaders = this._baseTableHeaders;
        let generatedTableData = [];
        let baseUrl = this.baseUrl;
        value.forEach(function (item) {
            let rowItem = {id: item.id};
            for (let key in item.valueByColumnApiNames) {
                let columnFieldName = baseTableHeaders.find(header => header.fieldApiName === key);
                rowItem[columnFieldName.fieldName] = item.valueByColumnApiNames[key];
            }

            rowItem['openRecordLink'] = baseUrl + '/' + item.id;
            if (item.isSelected) {
                rowItem['dynamicIconText'] = 'Delete';
                rowItem['dynamicIcon'] = 'utility:delete';
                rowItem['dynamicIconTitle'] = 'Delete';
            }
            if (item.isNotSelected) {
                rowItem['dynamicIconText'] = 'Add';
                rowItem['dynamicIcon'] = 'utility:add';
                rowItem['dynamicIconTitle'] = 'Add';
            }
            if (item.isExclusion) {
                rowItem['dynamicIconText'] = 'Is Exclusion';
                rowItem['dynamicIcon'] = 'utility:error';
                rowItem['dynamicIconTitle'] = 'Is Exclusion';
            }

            generatedTableData.push(rowItem);
        });
        this.generatedTableData = generatedTableData;
    }

    connectedCallback() {
        this.isLoading = true;
        this.isInitLoading = true;
        this.getTablePreviewSetting();
        this.refreshPreview();
    }

    getTablePreviewSetting() {
        ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_ObjectGroupPreviewTableActionPackage.GetTablePreviewSetting',
            requestData: {
                recordId: this.recordId
            }
        })
            .then(response => {
                if (response.isSuccess) {
                    let columns = JSON.parse(response.result.availableColumns);
                    let availableColumns = [];
                    for (let key in columns) {
                        availableColumns.push({
                            label: columns[key],
                            value: key
                        });
                    }
                    availableColumns.sort(function (item1, item2) {
                        return item1.label > item2.label ? 1 : -1;
                    });
                    this.availableColumns = availableColumns;
                    this.requiredColumns = JSON.parse(response.result.requiredColumns);
                    this.selectedColumns = JSON.parse(response.result.selectedColumns);
                } else if (response.errorMessage) {
                    this.showNotification('', response.errorMessage, CtNotification.TYPE.error);
                }
            })
            .catch(err => {
                console.error(err);
                this.showNotification('', err, CtNotification.TYPE.error);
            })
    }

    refreshPreview() {
        let datatable = this.template.querySelector('lightning-datatable');
        if (datatable) {
            datatable.enableInfiniteLoading = true;
            this.loadMoreStatus = '';
        }
        this.validateAndRefreshFilters();
    }

    changeColumns(event) {
        this.selectedColumns = event.detail.value;
    }

    openSettingModal() {
        const customModal = this.template.querySelector('c-ct-custom-modal[data-id="selectColumnsSettingModal"]');
        if (customModal) {
            customModal.showModal();
        }
    }

    closeSettingModal() {
        const customModal = this.template.querySelector('c-ct-custom-modal[data-id="selectColumnsSettingModal"]');
        if (customModal) {
            customModal.hideModal();
        }
    }

    closeSettingModalAndRefresh() {
        this.closeSettingModal();
        this.refreshPreview();
    }

    saveSettingModal() {
        this.saveSelectedColumns();
    }

    saveSelectedColumns() {
        this.isLoading = true;
        ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_ObjectGroupPreviewTableActionPackage.SaveSelectedColumns',
            requestData: {
                recordId: this.recordId,
                selectedColumns: this.selectedColumns
            }
        })
            .then(response => {
                if (response.isSuccess) {
                    this.showNotification('', 'Record updated', CtNotification.TYPE.success);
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

    openSelectAllModal() {
        const customModal = this.template.querySelector('c-ct-custom-modal[data-id="addAllSelectedSObjects"]');
        if (customModal) {
            customModal.showModal();
        }
    }

    closeSelectAllModal() {
        const customModal = this.template.querySelector('c-ct-custom-modal[data-id="addAllSelectedSObjects"]');
        if (customModal) {
            customModal.hideModal();
            this.selectAllStatusInfo = labels.selectAllBaseStatus;
        }
    }

    initAllCalculation() {
        this.selectAllStatusInfo = 'Processing...';
        this.isLoading = true;
        ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_ObjectGroupPreviewTableActionPackage.RunGroupCalculation',
            requestData: {recordId: this.recordId, isTerritorySelection: this.isTerritorySelection}
        })
            .then(response => {
                if (response.isSuccess) {
                    this.showNotification(CtNotification.TITLE.success, response.result, CtNotification.TYPE.info);
                } else if (response.errorMessage) {
                    this.showNotification(CtNotification.TITLE.error, response.errorMessage, CtNotification.TYPE.error);
                } else if (response.result) {
                    this.showNotification(CtNotification.TITLE.error, response.result, CtNotification.TYPE.error);
                }
            })
            .catch(err => {
                console.error(err);
            })
            .finally(() => {
                this.closeSelectAllModal();
                this.isLoading = false;
            })
    }

    validateAndRefreshFilters() {
        const selectedEvent = new CustomEvent("validation", {});
        this.dispatchEvent(selectedEvent);
    }

    @api
    getSObjectFromTerritories() {
        this.isLoading = true;

        let sortedByApiName = this._baseTableHeaders.find(header => header.fieldName === this.sortedBy);

        ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_ObjectGroupPreviewTableActionPackage.SelectSObjectInTerritoriesForCurrentUser',
            requestData: {
                recordId: this.recordId,
                sortOrder: this.sortDirection,
                sortedBy: sortedByApiName?.fieldApiName,
                selectedColumns: this.selectedColumns
            }
        })
            .then(response => {
                if (response.isSuccess) {
                    this.baseUrl = response.result.baseUrl;
                    this.baseTableHeaders = JSON.parse(response.result.headerRows);
                    this.baseSelectedSObjects = JSON.parse(response.result.rows);
                    if (!this.isInitLoading) this.showNotification(CtNotification.TITLE.info, 'Records refreshed', CtNotification.TYPE.info);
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
                if (this.isInitLoading) this.isInitLoading = false;
            })
    }

    @api
    selectSObjects() {
        this.isLoading = true;

        let sortedByApiName = this._baseTableHeaders.find(header => header.fieldName === this.sortedBy);

        ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_ObjectGroupPreviewTableActionPackage.SelectSObjectsByRuleItems',
            requestData: {
                recordId: this.recordId,
                filters: this.filters,
                filterLogic: this.filterLogic,
                sortOrder: this.sortDirection,
                sortedBy: sortedByApiName?.fieldApiName,
                selectedColumns: this.selectedColumns
            }
        })
            .then(response => {
                if (response.isSuccess) {
                    this.baseUrl = response.result.baseUrl;
                    this.baseTableHeaders = JSON.parse(response.result.headerRows);
                    this.baseSelectedSObjects = JSON.parse(response.result.rows);
                    if (!this.isInitLoading) this.showNotification(CtNotification.TITLE.info, 'Records refreshed', CtNotification.TYPE.info);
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
                if (this.isInitLoading) this.isInitLoading = false;
            })
    }

    handleSort(event) {
        const {fieldName: sortedBy} = event.detail;

        // let columnFieldName = this._baseTableHeaders.find(header => header.fieldName === sortedBy);

        if (this.sortedBy !== sortedBy) {
            this.sortDirection = 'asc';
        } else if (this.sortDirection !== 'asc') {
            this.sortDirection = 'asc';
        } else {
            this.sortDirection = 'desc';
        }
        this.sortedBy = sortedBy;

        this.refreshPreview();
    }

    loadMorePreviewRecords(event) {
        event.target.isLoading = true;
        this.loadMoreStatus = 'Loading';

        let selectedRecordIds = [];
        this._baseSelectedSObjects.forEach(function (item) {
            selectedRecordIds.push(item.id);
        });

        if (this.isTerritorySelection) {
            this.loadMoreFromTerritory(selectedRecordIds)
        } else {
            this.loadMoreWithFilters(selectedRecordIds);
        }
    }

    loadMoreFromTerritory(selectedRecordIds) {
        let sortedByApiName = this._baseTableHeaders.find(header => header.fieldName === this.sortedBy);

        ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_ObjectGroupPreviewTableActionPackage.SelectSObjectInTerritoriesForCurrentUser',
            requestData: {
                recordId: this.recordId,
                sortOrder: this.sortDirection,
                sortedBy: sortedByApiName?.fieldApiName,
                selectedRecordIds: selectedRecordIds,
                selectedColumns: this.selectedColumns
            }
        })
            .then(response => {
                if (response.isSuccess) {
                    let selectedRows = JSON.parse(response.result.rows);
                    let datatable = this.template.querySelector('lightning-datatable');
                    if (!selectedRows.length) {
                        datatable.enableInfiniteLoading = false;
                        this.loadMoreStatus = 'No more data to load';
                    } else {
                        let baseSelectedSObjects = this._baseSelectedSObjects;
                        this.baseSelectedSObjects = baseSelectedSObjects.concat(selectedRows);
                        this.loadMoreStatus = '';
                    }
                    datatable.isLoading = false;
                } else if (response.errorMessage) {
                    this.showNotification('', response.errorMessage, CtNotification.TYPE.error);
                }
            })
            .catch(err => {
                console.error(err);
                this.showNotification('', err, CtNotification.TYPE.error);
            })
    }

    loadMoreWithFilters(selectedRecordIds) {
        let sortedByApiName = this._baseTableHeaders.find(header => header.fieldName === this.sortedBy);

        ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_ObjectGroupPreviewTableActionPackage.SelectSObjectsByRuleItems',
            requestData: {
                recordId: this.recordId,
                filters: this.filters,
                filterLogic: this.filterLogic,
                sortOrder: this.sortDirection,
                sortedBy: sortedByApiName?.fieldApiName,
                selectedRecordIds: selectedRecordIds,
                selectedColumns: this.selectedColumns
            }
        })
            .then(response => {
                if (response.isSuccess) {
                    let selectedRows = JSON.parse(response.result.rows);
                    let datatable = this.template.querySelector('lightning-datatable');
                    if (!selectedRows.length) {
                        datatable.enableInfiniteLoading = false;
                        this.loadMoreStatus = 'No more data to load';
                    } else {
                        let baseSelectedSObjects = this._baseSelectedSObjects;
                        this.baseSelectedSObjects = baseSelectedSObjects.concat(selectedRows);
                        this.loadMoreStatus = '';
                    }
                    datatable.isLoading = false;
                } else if (response.errorMessage) {
                    this.showNotification('', response.errorMessage, CtNotification.TYPE.error);
                }
            })
            .catch(err => {
                console.error(err);
                this.showNotification('', err, CtNotification.TYPE.error);
            })
    }

    handleRowAction(event) {
        const action = event.detail.action.name;

        switch (action) {
            case 'openRecord':
                let url = this.baseUrl + '/' + event.detail.row.id;
                window.open(url, "_blank");
                break;
            case 'editMember':
                this.editMemberHandler(event);
                break;
        }
    }

    editMemberHandler(event) {
        let sObjectId = event.detail.row.id;
        let baseSObjectData = this._baseSelectedSObjects.find(item => item.id === sObjectId);
        if (baseSObjectData.isSelected || baseSObjectData.isExclusion) {
            this.deleteGroupMember(event);
        } else if (baseSObjectData.isNotSelected) {
            this.addGroupMember(event);
        }
    }

    addGroupMember(event) {
        let sObjectId = event.detail.row.id;
        let ids = [];
        ids.push(sObjectId);

        this.isLoading = true;
        return ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_ObjectGroupPreviewTableActionPackage.AddManualGroupMember',
            requestData: {
                recordId: this.recordId,
                sObjectIds: ids
            }
        })
            .then(response => {
                if (response.isSuccess) {
                    this.showNotification(CtNotification.TITLE.success, 'Member added', CtNotification.TYPE.success);
                    this._baseSelectedSObjects.forEach(function (item) {
                        if (item.id === sObjectId) {
                            item.isNotSelected = false;
                            item.isSelected = true;
                            item.isExclusion = false;
                        }
                    });
                    let generatedTableData = JSON.parse(JSON.stringify(this.generatedTableData));
                    generatedTableData.forEach(function (item) {
                        if (item.id === sObjectId) {
                            item['dynamicIconText'] = 'Delete';
                            item['dynamicIcon'] = 'utility:delete';
                            item['dynamicIconTitle'] = 'Delete';
                        }
                    });
                    this.generatedTableData = generatedTableData;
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

    deleteGroupMember(event) {
        let sObjectId = event.detail.row.id;
        let ids = [];
        ids.push(sObjectId);

        this.isLoading = true;
        return ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_ObjectGroupPreviewTableActionPackage.DeleteManualGroupMember',
            requestData: {
                recordId: this.recordId,
                sObjectIds: ids,
            }
        })
            .then(response => {
                if (response.isSuccess) {
                    this.showNotification(CtNotification.TITLE.success, 'Member removed', CtNotification.TYPE.success);
                    this._baseSelectedSObjects.forEach(function (item) {
                        if (item.id === sObjectId) {
                            item.isNotSelected = true;
                            item.isSelected = false;
                            item.isExclusion = false;
                        }
                    });
                    let generatedTableData = JSON.parse(JSON.stringify(this.generatedTableData));
                    generatedTableData.forEach(function (item) {
                        if (item.id === sObjectId) {
                            item['dynamicIconText'] = 'Add';
                            item['dynamicIcon'] = 'utility:add';
                            item['dynamicIconTitle'] = 'Add';
                        }
                    })
                    this.generatedTableData = generatedTableData;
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
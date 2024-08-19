import { LightningElement, track, api, wire } from 'lwc';
import getInventoryRecords from '@salesforce/apex/InventoryTransferController.getInventoryRecords';
import getInventoryRecordsBySalesOrder from '@salesforce/apex/InventoryTransferController.getInventoryRecordsBySalesOrder';
import createRmaRecords from '@salesforce/apex/InventoryTransferController.createRmaRecords';
import transferProducts from '@salesforce/apex/InventoryTransferController.transferProducts';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import isAssetRecoveryUser from '@salesforce/customPermission/Asset_Recovery';
import ROLI_OBJECT from '@salesforce/schema/ReturnOrderLineItem';
import RETURN_ORDER from '@salesforce/schema/ReturnOrder';
import RMA_FIELD from '@salesforce/schema/ReturnOrderLineItem.RMA_Type__c';
import RMAREASON_FIELD from '@salesforce/schema/ReturnOrderLineItem.ReasonForReturn';
import RETURNORDERCATEGORY_FIELD from '@salesforce/schema/ReturnOrder.Return_Order_Category__c';
import DefaultRmaReasonForReturn from '@salesforce/label/c.DefaultRmaReasonForReturn';
import DefaultRmaType from '@salesforce/label/c.DefaultRmaType';

export default class InventoryTransfer extends LightningElement {
    @api fromObjectName;
    @api recordId;
    @api ccrId;
    @api action;
    @api fromCcr;

    @track toObjectName;
    @track toRecordId;
    @track records;
    @track rmaRecords;
    @track picklistOptions = [];
    @track reasonOptions = [];
    @track categoryOptions = [];
    showRecords = false;
    showRMA = false;
    rmaButton = false;
    transferButton = false;
    isARUser = false;
    patientToPatient = false;
    @track selectedRecords = [];
    @track error;
    assetDelete = 'No';
    isFromPatient;
    isFromLocation;
    isToPatient;
    isToLocation;
    isBySalesOrder;
    salesOrderNumber;
    noData;
    errorMessageToDisplay;
    incorrectData = false;
    loaded = true;
    returnOrderCategory;
    hazmat = false;
    dlOnReceipt = false;
    isp = false;
    holter = false;
    ibCleaning = false;
    p1s1 = false;
    isPatientEndingUse = false;
    ccrNumber;
    notes;
    returnOrderParams;


    get options() {
        return [
            { label: 'Yes', value: 'Yes' },
            { label: 'No', value: 'No' },
        ];
    }

    get choices() {
        return [
            { label: 'Patient', value: 'Patient' },
            { label: 'Location', value: 'Location' },
        ];
    }

    get rmaChoices(){
        return[
            { label: 'Patient', value: 'Patient' },
            { label: 'Location', value: 'Location' },
            { label: 'By Sales Order Number', value: 'SalesOrder' },
        ];
    }

    get isTransferAction() {
        return this.action === 'Transfer';
    }

    get isRMAAction() {
        return this.action === 'RMA';
    }

    @track columns = [
        { label: 'Product Name', fieldName: 'productName', type: 'text', sortable: true },
        { label: 'Product Family', fieldName: 'productFamily', type: 'text', sortable: true },
        { label: 'Serial Number', fieldName: 'serialNumber', type: 'text', sortable: true },
        {label: 'Sales Order Number', fieldName:'salesOrderNumber', type:'text',sortable:true},
        { label: 'End of Use Date', fieldName: 'usageEndDate', type: 'Date', sortable: true },
        { label: 'RMA Number', fieldName: 'rmaLink', type: 'url', typeAttributes: {label: { fieldName: 'rmaNumber'},target : '_self'} },
        { label: 'RMA Type', fieldName: 'rmaType', type: 'text', sortable: true },
        { label: 'CCR', fieldName: 'ccr', type: 'text' },
        { label: 'Quantity', fieldName: 'rmaQty', type: 'Number', sortable: true }
    ];

    @track selColumns = [
        { label: 'Product Name', fieldName: 'productName', type: 'text', sortable: true },
        { label: 'Product Code', fieldName: 'productCode', type: 'text', sortable: true },
        { label: 'Product Family', fieldName: 'productFamily', type: 'text', sortable: true },
        {label: 'Sales Order Number', fieldName:'salesOrderNumber', type:'text',sortable:true},
        { label: 'Product Category', fieldName: 'productCategory', type: 'text', sortable: true },
        { label: 'Serial Number', fieldName: 'serialNumber', type: 'text', sortable: true },
        { label: 'End of Use Date', fieldName: 'usageEndDate', type: 'Date', sortable: true },
        { label: 'Quantity on Hand', fieldName: 'qty', type: 'Number', sortable: true }
    ];

    filter = {
        criteria: [
            {
                fieldPath: 'RecordType.Name',
                operator: 'eq',
                value: 'Patient',
            },
        ],
        filterLogic: '1',
    };

    connectedCallback(){
        this.isARUser = isAssetRecoveryUser;
        this.isFromPatient = this.fromObjectName == 'Patient' ? true : false;
        this.isFromLocation = this.fromObjectName == 'Location' ? true : false;
        this.toObjectName = 'Patient';
        this.isToPatient = true;
        if(this.recordId != null){
            this.fetchInventoryDetails();
        }
    }

    @wire(getObjectInfo, { objectApiName: ROLI_OBJECT })
    objectInfo;

    @wire(getObjectInfo, { objectApiName: RETURN_ORDER })
    returnorderobjectInfo;

    @wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: RMA_FIELD })
    wiredPicklistTypeValues({ error, data }) {
        if (data) {
            if(this.isARUser){
                this.picklistOptions = [
                    {label: '02 - Routine Maintenance', value: '02 - Routine Maintenance'},
                    {label: '73 - Lost equipment', value: '73 - Lost equipment'}
                ];
            }else{
                this.picklistOptions = data.values.map(item => ({ label: item.label, value: item.value }));
            }
        } else if (error) {
            this.error = error;
            console.error('Error retrieving Type picklist values:', error);
        }
    }

    @wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: RMAREASON_FIELD })
    wiredPicklistValues({ error, data }) {
        if (data) {    
                this.reasonOptions = data.values.map(item => ({ label: item.label, value: item.value }));
        } else if (error) {
            this.error = error;
            console.error('Error retrieving Reason picklist values:', error);
        }
    }

    @wire(getPicklistValues, { recordTypeId: '$returnorderobjectInfo.data.defaultRecordTypeId', fieldApiName: RETURNORDERCATEGORY_FIELD })
    wiredPicklistCategoryValues({ error, data }) {
        if (data) {       
            if(this.fromCcr){
                let ccrList = data.values.filter((ccr) => ccr.label.startsWith('CCR'));
                this.categoryOptions = ccrList.map(item => ({ label: item.label, value: item.value }));
            }else{
                this.categoryOptions = data.values.map(item => ({ label: item.label, value: item.value }));
            }
        } else if (error) {
            this.error = error;
            console.error('Error retrieving Reason picklist values:', error);
        }
    }

    fetchInventoryDetails(){
        getInventoryRecords({ objectName: this.fromObjectName, recordId: this.recordId })
        .then(result =>{
                if(this.fromObjectName == 'Patient') {
                    this.records = result.map(rec => ({
                        Id: rec.invRecord.Id,
                        IsSerialized: rec.invRecord.IsSerialized__c,
                        product2Id: rec.invRecord.Product2Id,
                        productName: rec.invRecord.Product2 != undefined ? rec.invRecord.Product2.Name : '',
                        productFamily: rec.invRecord.Product2.Family,
                        productCategory: rec.invRecord.Product2.Product_Category__c,
                        productCode: rec.invRecord.Product2.ProductCode,
                        serialNumber: rec.invRecord.SerialNumber,
                        isDisabled: rec.invRecord.Product2.IsSerialized,
                        inRMA : rec.rma != undefined ? true : false,
                        rmaNumber: rec.rma != undefined ? (rec.rma.RMA__c != undefined ? rec.rma.RMA__c : null ) : '',
                        rmaType: rec.rma != undefined ? rec.rma.RMA_Type__c : DefaultRmaType,
                        rmaLink: rec.rma != undefined && rec.rma.RMA__c != undefined ? '/' + rec.rma.Id : '',
                        rmaQty: rec.rma != undefined ? rec.rma.QuantityReturned : '',
                        rmaReason: rec.rma != undefined ? rec.rma.ReasonForReturn : DefaultRmaReasonForReturn,
                        ccr: rec.rma != undefined && rec.rma.CCR__r != undefined ? rec.rma.CCR__r.CCR_Number__c : '',
                        usageEndDate: rec.invRecord.Case__c != undefined ? rec.invRecord.Case__r.End_of_Use_Date__c : '',
                        qty: rec.invRecord.Quantity != undefined ? rec.invRecord.Quantity : 1,
                        quantity: 1,
                        incorrectQty: false,
                        salesOrderNumber: rec.invRecord.SalesOrder__c!=undefined? rec.invRecord.SalesOrder__c:''
                    }));
                }else if(this.fromObjectName == 'Location') {
                    this.records = result.map(rec => ({
                        Id: rec.invRecord.Id,
                        serializedProductId: rec.invRecord.ProductItemId != undefined ? rec.invRecord.Id : null,
                        productItemId: rec.invRecord.ProductItemId != undefined ? rec.invRecord.ProductItemId : null,
                        product2Id: rec.invRecord.Product2Id,
                        productName: rec.invRecord.Product2 != undefined ? rec.invRecord.Product2.Name : '',
                        productFamily: rec.invRecord.Product2 != undefined ? rec.invRecord.Product2.Family : '',
                        productCode: rec.invRecord.Product2 != undefined ? rec.invRecord.Product2.ProductCode : '',
                        productCategory: rec.invRecord.Product2 != undefined ? rec.invRecord.Product2.Product_Category__c : '',
                        isDisabled: rec.invRecord.Product2 != undefined ? rec.invRecord.Product2.IsSerialized : false,
                        serialNumber: rec.invRecord.SerialNumber,
                        inRMA : rec.rma != undefined ? true : false,
                        rmaNumber: rec.rma != undefined ? (rec.rma.RMA__c != undefined ? rec.rma.RMA__c : null ) : '',
                        rmaType: rec.rma != undefined ? rec.rma.RMA_Type__c : DefaultRmaType,
                        rmaLink: rec.rma != undefined && rec.rma.RMA__c != undefined ? '/' + rec.rma.Id : '',
                        rmaQty: rec.rma != undefined ? rec.rma.QuantityReturned : '',
                        rmaReason: rec.rma != undefined ? rec.rma.ReasonForReturn : DefaultRmaReasonForReturn,
                        ccr: rec.rma != undefined && rec.rma.CCR__r != undefined ? rec.rma.CCR__r.CCR_Number__c : '',
                        qty: rec.invRecord.QuantityOnHand != undefined ? rec.invRecord.QuantityOnHand : 1,
                        quantity: 1,
                        incorrectQty: false,
                        salesOrderNumber:rec.salesOrderNumber !=null ? rec.salesOrderNumber:''
                    }));
                } 
                this.rmaRecords = this.records.filter(rma => rma.inRMA);
                this.records = this.records.filter(rec => !rec.inRMA);
                if(this.action === 'RMA'){
                    this.records = this.records.filter(rec => rec.serialNumber!=null)
                }
                this.showRecords = this.records.length > 0 ? true : false;
                this.showRMA = this.rmaRecords.length > 0 ? true : false;
                this.error = undefined;
                this.noData = !this.showRecords &&  !this.showRMA ? true : false;
            }).catch(error => {
                this.records = undefined;
                console.log('Error--'+ JSON.stringify(error));
                this.error = error;
                this.errorHandling();
            })
        }

    get isButtonDisabled() {
        return this.selectedRecords.length === 0;
    }

    get isRMADisabled() {
        return this.selectedRecords.length === 0 ;
    }

    get isTransferDisabled() {
        return this.selectedRecords.length === 0 || this.toRecordId == null;
    }

    handleFromChange(event){
        if(event.target.label == 'Transfer From'){
            this.isFromPatient = event.target.value == 'Patient' ? true : false;
            this.isFromLocation = event.target.value == 'Location' ? true : false;
            this.isBySalesOrder = event.target.value == 'SalesOrder' ? true : false;
            this.fromObjectName = event.target.value;
            this.recordId = null;
            this.showRMA = false;
            this.showRecords = false;
            this.selectedRecords = [];
            this.records = null;
            this.incorrectData = false;
            this.salesOrderNumber = null;
        }else if(event.target.label == 'Transfer To'){
            this.isToPatient = event.target.value == 'Patient' ? true : false;
            this.isToLocation = event.target.value == 'Location' ? true : false;
            this.toObjectName = event.target.value;
            this.toRecordId = null;
            this.showRMA = false;
            this.showRecords = false;
            this.selectedRecords = [];
            this.records = null;
            this.incorrectData = false;
        }else if(event.target.dataset.from == 'fp' || event.target.dataset.from == 'fl'){
            this.recordId = event.detail.recordId;
        }
        else if(event.target.dataset.to == 'tp' || event.target.dataset.to == 'tl'){
            this.toRecordId = event.detail.recordId;
        }
        else if(event.target.label =='Sales Order'){
            this.salesOrderNumber = event.target.value;
        }
        if(this.recordId != null){
            this.patientToPatient = this.fromObjectName == 'Patient' && this.toObjectName == 'Location' ? true : false;
            this.fetchInventoryDetails();
        }else{
            this.showRMA = false;
            this.showRecords = false;
            this.selectedRecords = [];
            this.records = null;
            this.incorrectData = false;
        }
    }
        
    handleRowSelection(event) { 
        this.selectedRecords = event.detail.selectedRows;
    }

    transferRecords() {
        this.transferButton = true;
        this.rmaButton = false;
    }

    createRMA(){
        this.transferButton = false;
        this.rmaButton = true;
    }

    handleAssetDeletion(event){
        
        this.assetDelete = event.target.value;
    }

    saveRMA(){
        this.loaded = false;
        for(var i=0; i<this.selectedRecords.length; i++){
            if(this.selectedRecords[i].incorrectQty){
                this.incorrectData = true;
            }
        }

        this.returnOrderParams = {
            category: this.returnOrderCategory,
            hazmat: this.hazmat,
            dlOnReceipt: this.dlOnReceipt,
            isp: this.isp,
            holter: this.holter,
            ibCleaning: this.ibCleaning,
            p1s1: this.p1s1,
            isPatientEndingUse: this.isPatientEndingUse,
            notes: this.notes
        };
        if(!this.incorrectData){
            createRmaRecords({ objectName: this.fromObjectName, recordId: this.recordId, ccrId: this.ccrId, selectedRecJson: this.selectedRecords,returnOrderParams:this.returnOrderParams })
            .then(result => {
                this.error = undefined;
                this.loaded = true;
                window.location.reload();
            })
            .catch(error => {
                console.log('Error--'+ error);
                this.loaded = true;
                this.error = error;
                this.errorHandling();
            })
        }else{
            this.loaded = true;
        }
    }

    saveTansfer(){
        this.loaded = false;
        for(var i=0; i<this.selectedRecords.length; i++){
            if(this.selectedRecords[i].incorrectQty){
                this.incorrectData = true;
            }
        }

        if(!this.incorrectData){
            transferProducts({ objectName: this.fromObjectName, recordId: this.recordId, toObjectName: this.toObjectName, toRecordId: this.toRecordId, selectedRecJson: this.selectedRecords, deletAssets: this.assetDelete })
            .then(result => {
                this.error = undefined;
                this.loaded = true;
                window.location.reload();
            })
            .catch(error => {
                console.log('Error--'+ error);
                this.loaded = true;
                this.error = error;
                this.errorHandling();
            })
        }else{
            this.loaded = true;
        }
    }

    handlePicklistChange(event) {
        const selectedRowId = event.target.dataset.id;
        const selectedRow = this.selectedRecords.find(row => row.Id === selectedRowId);
        if (selectedRow) {
            selectedRow.rmaType = event.detail.value;
        }
    }

    handleReasonChange(event) {
        const selectedRowId = event.target.dataset.id;
        const selectedRow = this.selectedRecords.find(row => row.Id === selectedRowId);
        if (selectedRow) {
            selectedRow.rmaReason = event.detail.value;
        }
    }

    handleQtyChange(event){
        this.incorrectData = false;
        const selectedRowId = event.target.dataset.qty;
        const selectedRow = this.selectedRecords.find(row => row.Id === selectedRowId);
        if (selectedRow) {
            selectedRow.quantity = event.detail.value;
            if(selectedRow.quantity > selectedRow.qty){
                selectedRow.incorrectQty = true;
            }else{
                selectedRow.incorrectQty = false;
            }
        }
    }

    handleReturnOrderFieldsChange(event){
        const fieldName = event.target.label;
        const value = event.target.type === 'checkbox' ? event.target.checked : event.target.value;
        switch(fieldName) {
            case 'Return Order Category':
                this.returnOrderCategory = value;
                break;
            case 'HazMat':
                this.hazmat = value;
                break;
            case 'DLOnReceipt':
                this.dlOnReceipt = value;
                break;
            case 'ISP':
                this.isp = value;
                break;
            case 'Holter':
                this.holter = value;
                break;    
            case 'IBCleaning':
                this.ibCleaning = value;
                break;
            case 'P1S1':
                this.p1s1 = value;
                break;
            case 'Is Patient Ending Use':
                this.isPatientEndingUse = value;
                break;    
            case 'CCR #':
                this.ccrNumber = value;
                break;
            case 'Notes':
                this.notes = value;
                break;
            default:
                break;
        }
    }

    handleCaseChange(event){
        this.ccrId = event.target.value;
    }

    fetchSerializedProducts(){
        this.loaded = false;
        getInventoryRecordsBySalesOrder({ salesOrderNumber: this.salesOrderNumber})
        .then(result =>{
            this.records = result.map(rec => ({
                        Id: rec.invRecord.Id,
                        serializedProductId: rec.invRecord.ProductItemId != undefined ? rec.invRecord.Id : null,
                        productItemId: rec.invRecord.ProductItemId != undefined ? rec.invRecord.ProductItemId : null,
                        product2Id: rec.invRecord.Product2Id,
                        productName: rec.invRecord.Product2 != undefined ? rec.invRecord.Product2.Name : '',
                        productFamily: rec.invRecord.Product2 != undefined ? rec.invRecord.Product2.Family : '',
                        productCode: rec.invRecord.Product2 != undefined ? rec.invRecord.Product2.ProductCode : '',
                        productCategory: rec.invRecord.Product2 != undefined ? rec.invRecord.Product2.Product_Category__c : '',
                        isDisabled: rec.invRecord.Product2 != undefined ? rec.invRecord.Product2.IsSerialized : false,
                        serialNumber: rec.invRecord.SerialNumber,
                        inRMA : rec.rma != undefined ? true : false,
                        rmaNumber: rec.rma != undefined ? (rec.rma.RMA__c != undefined ? rec.rma.RMA__c : null) : '',
                        rmaType: rec.rma != undefined ? rec.rma.RMA_Type__c : DefaultRmaType,
                        rmaLink: rec.rma != undefined && rec.rma.RMA__c != undefined ? '/' + rec.rma.Id : '',
                        rmaQty: rec.rma != undefined ? rec.rma.QuantityReturned : '',
                        rmaReason: rec.rma != undefined ? rec.rma.ReasonForReturn : DefaultRmaReasonForReturn,
                        ccr: rec.rma != undefined && rec.rma.CCR__r != undefined ? rec.rma.CCR__r.CCR_Number__c : '',
                        qty: rec.invRecord.QuantityOnHand != undefined ? rec.invRecord.QuantityOnHand : 1,
                        quantity: 1,
                        incorrectQty: false
                    }));
                this.rmaRecords = this.records.filter(rma => rma.inRMA);
                this.records = this.records.filter(rec => !rec.inRMA);
                this.showRecords = this.records.length > 0 ? true : false;
                this.showRMA = this.rmaRecords.length > 0 ? true : false;
                this.error = undefined;
                this.noData = !this.showRecords &&  !this.showRMA ? true : false;
                this.loaded = true;
            }).catch(error => {
                this.records = undefined;
                console.log('Error--'+ JSON.stringify(error));
                this.error = error;
                this.loaded = true;
                this.errorHandling();
            })
    }

    errorHandling(){
        this.errorMessageToDisplay = 'An error occurred \n';
        if(this.error.body){
            if (Array.isArray(this.error.body)) {
                this.errorMessageToDisplay += this.error.body.map(e => e.message).join(', ');
            }
            else if(typeof this.error.body === 'object'){
                let fieldErrors = this.error.body.fieldErrors;
                let pageErrors = this.error.body.pageErrors;
                let duplicateResults = this.error.body.duplicateResults;
                let exceptionError = this.error.body.message;
 
                if(exceptionError && typeof exceptionError === 'string') {
                    this.errorMessageToDisplay += exceptionError;
                }
                
                if(fieldErrors){
                    for(var fieldName in fieldErrors){
                        let errorList = fieldErrors[fieldName];
                        for(var i=0; i < errorList.length; i++){
                            this.errorMessageToDisplay += errorList[i].statusCode + ' ' + fieldName + ' ' + errorList[i].message + ' ';
                        }
                    }
                }
        
                if(pageErrors && pageErrors.length > 0){
                    for(let i=0; i < pageErrors.length; i++){
                        this.errorMessageToDisplay += pageErrors[i].statusCode + ' '+ pageErrors[i].message;
                    }
                }
        
                if(duplicateResults && duplicateResults.length > 0){
                    this.errorMessageToDisplay += 'duplicate result error';
                }
            }  
        }
        // handles errors from the lightning record edit form
        if(this.error.message){
            this.errorMessageToDisplay += this.error.message;
        }
        if(this.error.detail){
            this.errorMessageToDisplay += this.error.detail;
        }
    }

}
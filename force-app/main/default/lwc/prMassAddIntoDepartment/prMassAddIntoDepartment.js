import { LightningElement, api, wire, track } from 'lwc';
import addRecordsToDepartment from '@salesforce/apex/MassAddIntoDepartmentController.addRecordsToDepartment';
import { getRecord } from "lightning/uiRecordApi";
import DEPARTMENT_ACCOUNT_FIELD from '@salesforce/schema/Department__c.Account__c';
import { ShowToastEvent } from 'lightning/platformShowToastEvent'
import { CloseActionScreenEvent } from 'lightning/actions';
import { subscribe, unsubscribe, onError, setDebugFlag, isEmpEnabled } from 'lightning/empApi';
import uId from '@salesforce/user/Id';

export default class PrMassAddIntoDepartment extends LightningElement {
    // Activity tracker
    isLoading = true; 

    // LWC data
    @api recordId;
    departmentId;
    openFromQuickAction = false;
    hospitalRecordId;
    @track selectedRecords = [];  

    // Platform Event Related
    subscription;
    channelName = '/event/New_Department__e';
    
    // Trying to wire the RecordId. If being opened from an account, we ignore by not checking any errors in the DATA
    @wire(getRecord, { recordId: '$recordId', fields: [DEPARTMENT_ACCOUNT_FIELD] })
    getDepartmentRelatedHospital( {data, error}) {
        if (data && data.fields) {
            // Setting LWC data when opening the LWC from the quick action
            this.hospitalRecordId = data.fields.Account__c.value;
            this.departmentId = this.recordId;
            this.openFromQuickAction = true;
        }
        
        this.isLoading = false;
    }

    connectedCallback() {       
        // Register error listener       
        this.registerErrorListener(); 
        
        // Setting LWC data upong receiving the Platform Event
        subscribe(this.channelName, -1, (response) => {
            // Restricting the LWC to appear only for the creator of the Platform Event
            console.log('received event: ' + JSON.stringify(response, null, 2));
            console.log('logged in user : ' + uId);
            if (response.data.payload.UserId__c == uId) {
                this.departmentId = response.data.payload.DepartmentId__c;
                this.hospitalRecordId = this.recordId;
            }
        }).then(response => {
            this.subscription = response;
        });   
    }

    registerErrorListener() {
        // Invoke onError empApi method
        onError(error => {
            console.log('Received error from server: ', JSON.stringify(error));
            // Error contains the server-side error
        });
    }
    closeAction(){
        this.departmentId = null;
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    // Custom Event Handlers
    deleteRecord(event) {
        const eventRecord = JSON.parse(event.detail);
        const indexToRemove = this.selectedRecords.findIndex(record => record.Id == eventRecord.Id);
        this.selectedRecords.splice(indexToRemove, 1);
        this.template.querySelector('c-pr-mass-add-into-department-search-records').tryDeselectRecord(eventRecord.Id);
    }

    selectRecord(event) {
        const eventRecord = JSON.parse(event.detail);
        this.selectedRecords.push(eventRecord);
    }

    // UI Getters
    get selectedRecordsCount() {
        return this.selectedRecords.length;
    }

    get addToDepartmentBtnDisabled() {
        return !this.selectedRecords.length;
    }

    addSelectedRecordsToDepartment() {
        this.isLoading = true;
        addRecordsToDepartment( {jsonRecords : JSON.stringify(this.selectedRecords), departmentId: this.departmentId})
        .then(successCount => {
            this.closeAction();
            if (successCount > 0) {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Success',
                    message: (successCount) + ' records were added to this Department out of the ' + this.selectedRecords.length + ' records selected.',
                    variant: 'success',
                }));
                this.selectedRecords = [];
            } else {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Information',
                    message: 'No records were added to this Department out of the ' + this.selectedRecords.length + ' records selected.',
                    variant: 'warning',
                }));
            }
        })
        .catch(error => {
            console.log(JSON.stringify(error, null, 2));
            console.error(error);
            this.dispatchEvent(new ShowToastEvent({
                title: 'Error',
                message: JSON.stringify(error),
                variant: 'error'
            }));
        })
        .finally(() => {
            this.isLoading = false;
        });
    }
}
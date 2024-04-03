import LightningModal from 'lightning/modal';
import {api, track} from "lwc";
import {ShowToastEvent} from 'lightning/platformShowToastEvent';

import fetchAccountIdFromContact from '@salesforce/apex/DepartmentMemberNewBtn.getAccountIdFromPredefinedContact';
import getAllContactRecords from '@salesforce/apex/DepartmentMemberNewBtn.getAllContactRecords';
import getAllDepartmentRecords from '@salesforce/apex/DepartmentMemberNewBtn.getAllDepartmentRecords';
import fetchContactsData from '@salesforce/apex/DepartmentMemberNewBtn.getContactsByAccountId';
import fetchAccountIdFromDepartment from '@salesforce/apex/DepartmentMemberNewBtn.getAccountIdFromPredefinedDepartment';
import fetchDepartmentsData from '@salesforce/apex/DepartmentMemberNewBtn.getDepartmentsByAccountId';
import fetchCurrentDepartmentData from '@salesforce/apex/DepartmentMemberNewBtn.getDepartmentDataById';
import saveRecord from '@salesforce/apex/DepartmentMemberNewBtn.saveRecord';

export default class DeparmentMemberPopup extends LightningModal {
    @api
    recordId;
    @track
    contactId;
    @track
    departmentId;
    @track
    departmentInfoField;
    @track
    accountId;
    @track
    contactsList = [];
    @track
    departmentsList = [];
    @track
    isContactPredefined = false;
    @track
    isDepartmentPredefined = false;
    @track
    createdRecordId;

    connectedCallback() {
        if (!this.recordId) {
            this.getAllRecordsData();
        } else {
            if (this.recordId.startsWith('003')) {
                this.setContactLookUpData();
            } else if (this.recordId.startsWith('a1G')) {
                this.setDepartmentLookupData();
                this.getPredefinedDepartmentLookupData();
            }
            this.fetchLookupData();
        }
    }

    getContactsLookupData() {
        fetchContactsData({accountId: this.accountId, departmentId: this.recordId}).then((result) => {
            if (result) {
                this.contactsList = JSON.parse(JSON.stringify(result));
            }
        })
            .catch((error) => {
                this.error = error;
            });
    }

    getDepartmentsLookupData() {
        fetchDepartmentsData({accountId: this.accountId}).then((result) => {
            if (result) {
                this.departmentsList = JSON.parse(JSON.stringify(result));
            }
        })
            .catch((error) => {
                this.error = error;
            });
    }

    getAllRecordsData() {
        getAllContactRecords().then(result => {
            this.contactsList = JSON.parse(JSON.stringify(result));
        }).catch(error => {
            console.log('Error during fetching all contact records', error?.message.body);
        }).finally(() => {
            getAllDepartmentRecords().then(result => {
                this.departmentsList = JSON.parse(JSON.stringify(result));
            }).catch(error => {
                console.log('Error during fetching all contact records', error?.message.body);
            })
        })
    }

    setDepartmentLookupData() {
        this.departmentId = this.recordId;
        this.isDepartmentPredefined = true;
    }

    getPredefinedDepartmentLookupData() {
        fetchCurrentDepartmentData({departmentId: this.departmentId})
            .then(result => {
                this.departmentInfoField = result.Department__c;
            })
    }

    setContactLookUpData() {
        this.contactId = this.recordId;
        this.isContactPredefined = true;
    }

    fetchLookupData() {
        if (this.isContactPredefined) {
            fetchAccountIdFromContact({contactId: this.contactId})
                .then(accountId => {
                    this.accountId = accountId;
                })
                .then(() => {
                    this.getDepartmentsLookupData();
                })
        } else if (this.isDepartmentPredefined) {
            fetchAccountIdFromDepartment({departmentId: this.departmentId})
                .then(accountId => {
                    this.accountId = accountId;
                })
                .then(() => {
                    this.getContactsLookupData();
                })
        }
    }

    isDataValid() {
        return !(!this.contactId || !this.departmentId);

    }

    saveRecord(isOnlySave) {
        if (!this.isDataValid()) {
            this.showNotification();
            return;
        }
        saveRecord({contactId: this.contactId, departmentId: this.departmentId})
            .then((result) => {
                if (result) {
                    this.createdRecordId = result;
                    console.log('Record was successfully created', result);
                }
            })
            .then(() => {
                if (isOnlySave) this.navigateToRecord();
            })
            .catch((error) => {
                console.log('error ', error);
            })
    }

    navigateToRecord() {
        window.open('/' + this.createdRecordId, '_top');
    }

    updateRecordView() {
        setTimeout(() => {
            eval("$A.get('e.force:refreshView').fire();");
        }, 2000);
    }

    showNotification() {
        const evt = new ShowToastEvent({
            bubbles: true,
            composed: true,
            title: 'Error',
            message: 'message',
            variant: 'error',
        });
        this.dispatchEvent(evt);
    }

    handleCancel() {
        window.history.back();
    }

    handleOnlySave() {
        this.saveRecord(true);
        this.navigateToRecord();
    }

    handleSave() {
        this.saveRecord(false);
        this.updateRecordView();
    }

    handleContactUpdate(event) {
        this.contactId = event.detail.selectedRecord.Id;
    }

    handleDepartmentUpdate(event) {
        this.departmentId = event.detail.selectedRecord.Id;
    }
}
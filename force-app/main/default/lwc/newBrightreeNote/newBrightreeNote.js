import { LightningElement, api, track, wire } from 'lwc';
import getRecordTypeIdByCaseServiceType from '@salesforce/apex/NewBTNoteController.getRecordTypeIdByCaseServiceType';
import getCaseInfo from '@salesforce/apex/NewBTNoteController.getCaseInfo';
import upsertTask from '@salesforce/apex/NewBTNoteController.upsertTask';
import getDefaultDate from '@salesforce/apex/NewBTNoteController.getDefaultDate';
import { getPicklistValuesByRecordType } from 'lightning/uiObjectInfoApi';
import Id from "@salesforce/user/Id";
import { CloseActionScreenEvent } from 'lightning/actions';
import { createRecord, updateRecord, deleteRecord } from 'lightning/uiRecordApi';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class NewBrightreeNote extends NavigationMixin(LightningElement) {
    _recordId;
    recordTypeId;
    caseInfo;
    typeOptions = [];
    assignedToOptions = [];
    brightreeComments;
    loadingRecordType = true;
    loadingCaseInfo = true;
    loadingPicklistValues = true;
    loadingSave;
    loadingDueDate;
    brightreeComments;
    @track
    task = {
        OwnerId: Id
    };

    @api
    get recordId() {
        return this._recordId;
    }

    set recordId(recordId) {
        this._recordId = recordId;
        this.task.WhatId = this.recordId;
    }

    get loading() {
        return this.loadingCaseInfo || this.loadingPicklistValues || this.loadingRecordType || this.loadingSave ||
            this.loadingDueDate;
    }

    get taskType() {
        return this.task.Type;
    }

    @wire(getRecordTypeIdByCaseServiceType, { caseId: '$recordId' })
    recordTypeIdResult({ data, error }) {
        if (data) {
            this.recordTypeId = data;
            this.task.RecordTypeId = this.recordTypeId;
            this.loadingRecordType = false;
        }
        if (error) {
            console.error(error);
        }
    }

    @wire(getCaseInfo, { caseId: '$recordId' })
    caseInfoResult({ data, error }) {
        if (data) {
            this.caseInfo = data;
            this.task.WhoId = this.caseInfo?.Account?.PersonContactId;
            this.loadingCaseInfo = false;
        }
        if (error) {
            console.error(error);
        }
    }

    @wire(getPicklistValuesByRecordType, {
        objectApiName: 'Task',
        recordTypeId: "$recordTypeId",
    })
    picklistValuesResult({ data, error }) {
        if (data) {
            this.typeOptions = data.picklistFieldValues?.Type?.values || [];
            this.assignedToOptions = data.picklistFieldValues?.Assigned_To__c?.values || [];
            this.loadingPicklistValues = false;
        }
        if (error) {
            console.error(error);
        }
    }

    @wire(getDefaultDate, {
        taskType: '$taskType',
        caseId: "$recordId",
    })
    defaultDueDateResult({ data, error }) {
        if (error) {
            console.error(error);
        } else {
            this.task.ActivityDate = data;
            this.loadingDueDate = false;
        }
    }

    handleTaskChange(event) {
        if (event.target.type === 'checkbox') {
            this.task[event.target.name] = event.target.checked;
        } else {
            this.task[event.target.name] = event.target.value;
        }

        if (event.target.name == 'Type') {
            this.loadingDueDate = true;
        }
    }

    handleChange(event) {
        this[event.target.name] = event.target.value;
    }

    handleCancel() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    async handleSave() {
        this.loadingSave = true;
        let isValidForm = [
            ...this.template.querySelectorAll('lightning-combobox'),
            ...this.template.querySelectorAll('lightning-textarea'),
            ...this.template.querySelectorAll('lightning-input'),
        ].every(field => {
            field.reportValidity();
            return field.checkValidity();
        })

        if (isValidForm) {
            let brightreeNotesJnRecordInput = { apiName: 'Brightree_Notes_Jn__c' };
            let createdBrightreeNotesJn = await createRecord(brightreeNotesJnRecordInput);
            try {
                let createdTask = await upsertTask({ task: { ...this.task, Brightree_Notes_Jn__c: createdBrightreeNotesJn.id, Description: this.brightreeComments } });
                await updateRecord({ fields: { Id: createdBrightreeNotesJn.id, Task_Id__c: createdTask.Id } });
                let brightreeCommentsRecordFields = { Brightree_Notes_Jn__c: createdBrightreeNotesJn.id, Comments__c: this.brightreeComments };
                let brightreeCommentsRecordInput = { apiName: 'Brightree_Comments__c', fields: brightreeCommentsRecordFields };
                await createRecord(brightreeCommentsRecordInput);
                this.navigateToRecordViewPage(createdTask.Id)
            } catch (error) {
                await deleteRecord(createdBrightreeNotesJn.id);
                this.showNotification({
                    title: 'Error',
                    message: error?.body?.pageErrors[0]?.message,
                    variant: 'error'
                });
            } finally {
                this.loadingSave = false;
            }
        }

        this.loadingSave = false
    }

    navigateToRecordViewPage(recordId) {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                actionName: 'view'
            }
        });
    }

    showNotification(args) {
        const evt = new ShowToastEvent(args);
        this.dispatchEvent(evt);
    }
    
}
import { LightningElement, api } from 'lwc';
import { NavigationMixin } from "lightning/navigation";
import { encodeDefaultFieldValues } from "lightning/pageReferenceUtils";
import getRecordTypeIdByCaseServiceType from '@salesforce/apex/NewBTNoteController.getRecordTypeIdByCaseServiceType';
import getCaseInfo from '@salesforce/apex/NewBTNoteController.getCaseInfo';

export default class NewBTNote extends NavigationMixin(LightningElement) {
    _recordId;

    @api
    get recordId() {
        return this._recordId;
    }

    set recordId(recordId) {
        if (recordId !== this._recordId) {
            this._recordId = recordId;
        }
    }
    
    @api
    recordTypeId;

    @api async invoke() {
        const defaultRecordTypeId = await getRecordTypeIdByCaseServiceType({caseId: this.recordId});
        const caseInfo = await getCaseInfo({caseId: this.recordId});
        const defaultValues = encodeDefaultFieldValues({
            WhoId: caseInfo?.Account?.PersonContactId,
            WhatId: this.recordId,
        });
        this[NavigationMixin.Navigate]({
            type: "standard__objectPage",
            attributes: {
              objectApiName: "Task",
              actionName: "new",
            },
            state : {
                nooverride: '1',
                recordTypeId: defaultRecordTypeId,
                defaultFieldValues: defaultValues
            }
          });
      
    }
}
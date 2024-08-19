import {  LightningElement, api } from 'lwc';

import NAME_FIELD from '@salesforce/schema/Case.Energy1_Joules__c';

export default class RecordEditFormExample extends LightningElement {
    // Expose a field to make it available in the template
    nameField = NAME_FIELD;

    // Flexipage provides recordId and objectApiName
    @api recordId;
    @api objectApiName;
}
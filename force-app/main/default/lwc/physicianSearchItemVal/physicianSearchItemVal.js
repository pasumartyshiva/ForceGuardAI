import { LightningElement, api, track } from 'lwc';

export default class PhysicianSearchItemVal extends LightningElement {
    @api physician = {};
    @api fieldName = '';

    @track shownVal = null;
    connectedCallback() {
        let fieldNameSplit = this.fieldName.split('.');

        fieldNameSplit.forEach(fieldName => {
            this.shownVal = this.shownVal == null ? this.physician[fieldName] : this.shownVal[fieldName];
        });

    }
    
}
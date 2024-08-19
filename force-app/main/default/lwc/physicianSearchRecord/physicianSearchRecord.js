import { LightningElement, api, wire, track }   from 'lwc';
import { getRecord }                            from 'lightning/uiRecordApi';
import { refreshApex }                          from '@salesforce/apex';

import PHYSICIANID                              from '@salesforce/schema/Case.Prescribing_Physician__c';
import PHYSICIANFIRSTNAME                       from '@salesforce/schema/Case.Prescribing_Physician__r.FirstName';
import PHYSICIANLASTNAME                        from '@salesforce/schema/Case.Prescribing_Physician__r.LastName';
import PHYSICIANNPI                             from '@salesforce/schema/Case.Prescribing_Physician__r.NPI__c';
import CASENUMBER                               from '@salesforce/schema/Case.CaseNumber';
import userId                                   from '@salesforce/user/Id';

export default class PhysicianSearchRecord extends LightningElement {

    @api recordId;
    @api isFromFlow = false;
    @api buttonLabel = 'Update Physician';
    @api headerLabel = 'Current Physician';
    @track physicianData = {};

    @api choosenRecord = '';
    @track choosenRecordData = {};
    setChoosenPhysician(event){
        console.log(event.detail);

        this.choosenRecord = JSON.stringify(event.detail);
        this.choosenRecordData = (event.detail);
        this.showModal = false;

        console.log(event.detail);
    }

    @track userId = userId;
    connectedCallback() {
        this.isLuan = this.userId == '0056w000003geJFAAY';
        if (this.choosenRecord != '') {
            this.choosenRecordData = JSON.parse(this.choosenRecord);
        }
    }
    
    @wire(getRecord, {
        recordId: '$recordId',
        fields:[PHYSICIANID, PHYSICIANFIRSTNAME, PHYSICIANLASTNAME, PHYSICIANNPI, CASENUMBER]
    }) wireuser(response){
        this._getRecordResponse = response;

        if (response.error) {
            this.error = response.error ; 
            console.log('this.error');
            console.log(this.error);
        } else if (response.data) {

            this.physicianData = {
                Id: response.data.fields.Prescribing_Physician__c.value,
                FirstName: response.data.fields.Prescribing_Physician__r.value.fields.FirstName.value,
                LastName: response.data.fields.Prescribing_Physician__r.value.fields.LastName.value,
                NPI__c: response.data.fields.Prescribing_Physician__r.value.fields.NPI__c.value,
            };
        }
    }

    @track showModal = false;
    openModal(){
        this.showModal = !this.showModal;
    }


    createdPhysicianUpdateCase(event){
        let physicianData = event.detail.physicianData;
        console.log({physicianData});
        this.showModal = false;
        refreshApex(this._getRecordResponse);
    }

}
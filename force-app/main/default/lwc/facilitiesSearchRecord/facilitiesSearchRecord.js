import { LightningElement, api, wire, track }   from 'lwc';
import { getRecord }                            from 'lightning/uiRecordApi';
import { refreshApex }                          from '@salesforce/apex';

import FACILITYID                               from '@salesforce/schema/Case.Facility__c';
import FACILITYNAME                             from '@salesforce/schema/Case.Facility__r.Name';
import FACILITYADDRESS                          from '@salesforce/schema/Case.Facility_Address__c';
import CASENUMBER                               from '@salesforce/schema/Case.CaseNumber';
import userId                                   from '@salesforce/user/Id';

export default class FacilitiesSearchRecord extends LightningElement {

    @api recordId;;
    @track facilityData = {};

    @track userId = userId;
    connectedCallback() {
        this.isLuan = this.userId == '0056w000003geJFAAY';
    }
    
    @wire(getRecord, {
        recordId: '$recordId',
        fields:[FACILITYID, FACILITYNAME, FACILITYADDRESS, CASENUMBER]
    }) wireuser(response){
        this._getRecordResponse = response;

        if (response.error) {
            this.error = response.error ; 
            console.log('this.error');
            console.log(this.error);
        } else if (response.data) {

            this.facilityData = {
                Id: response.data.fields.Facility__c.value,
                Name: response.data.fields.Facility__r.value.fields.Name.value,
                Address: response.data.fields.Facility_Address__c.value,
            };
        }
    }

    @track showModal = false;
    openModal(){
        this.showModal = !this.showModal;
    }


    createdFacilityUpdateCase(event){
        let facilityData = event.detail.facilityData;
        console.log({facilityData});
        this.showModal = false;
        refreshApex(this._getRecordResponse);
    }

}
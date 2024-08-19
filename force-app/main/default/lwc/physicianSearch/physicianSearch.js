import { LightningElement, track, api, wire }       from 'lwc';
import { NavigationMixin, CurrentPageReference }    from 'lightning/navigation';
import { ShowToastEvent }                           from 'lightning/platformShowToastEvent';
import userId                                       from '@salesforce/user/Id';
import { getRecord }                                from 'lightning/uiRecordApi';

import queryPhysicians                              from '@salesforce/apex/PhysicianApiCalloutService.queryPhysicians';
import linkPhysician                                from '@salesforce/apex/PhysicianSearch.linkPhysician';
import createPhysician                              from '@salesforce/apex/PhysicianSearch.createPhysician';
import createAndLinkPhysician                       from '@salesforce/apex/PhysicianSearch.createAndLinkPhysician';

import FACILITYID                                   from '@salesforce/schema/Case.Facility__c';
import FACILITYNAME                                 from '@salesforce/schema/Case.Facility__r.Name';
import FACILITYADDRESS                              from '@salesforce/schema/Case.Facility_Address__c';
import CASENUMBER                                   from '@salesforce/schema/Case.CaseNumber';

// [16:52] Shawn Sadecky
// Helps with differentiating similar names: 
// Primary Taxonomy
// Address/City/State
// Last Updated Date/Verified Date
// Alternate Names

// You can remove Facility Count, Facility Name, Quality Score.
 

export default class PhysicianSearch extends NavigationMixin(LightningElement) {
    columns = [
        { label: 'First Name',          fieldName: 'firstName',                 type: 'text' },
        { label: 'Last Name',           fieldName: 'lastName',                  type: 'text' },
        { label: 'NPI',                 fieldName: 'npi',                       type: 'text', initialWidth: 107 },
        // { label: 'Quality Score',       fieldName: 'qualityScore',              type: 'text', initialWidth: 130 },
        // { label: 'Facility Count',      fieldName: 'FacilityCount',             type: 'text', initialWidth: 130 },
    ];
    
    addresscolumns = [
        // { label: 'Facility Name',       fieldName: 'facilityName',              type: 'text', initialWidth: 107 },
        { label: 'Country',             fieldName: 'address.country',           type: 'text', initialWidth: 107 },
        { label: 'City',                fieldName: 'address.city',              type: 'text' },
        { label: 'State',               fieldName: 'address.state',             type: 'text', initialWidth: 130 },
        { label: 'Street',              fieldName: 'address.street',            type: 'text', initialWidth: 130 },
    ];


    @wire(CurrentPageReference)
    pageRef;

    @track userId = userId;
    @api recordId;
    async connectedCallback() {
        if (this.recordId) {
            console.log('Has recordId');
        } else {
            console.log('Hasn\'t recordId');

            const tabId = await this.getEnclosingTabId(this.pageRef);
            this.setTabLabel(tabId, 'Physician Search', '');
        }
    }

    /**
     * The Workspace API has a method called "getEnclosingTabId" which is
     * only available to Aura, not LWCs. Instead, search all current tabs
     * (including subtabs) for the tab which has a pageReference that matches
     * the one passed in
     */
    getEnclosingTabId = async currentPageRef => {
        const allTabs = await this.invokeWorkspaceAPI('getAllTabInfo');
        console.log(allTabs);
        

        const enclosingTab = allTabs
            .flatMap(t => [t, ...t.subtabs])
            .find(t => this.arePageRefsEqual(t.pageReference, currentPageRef));

        console.log('enclosing tab', enclosingTab);
        if (!enclosingTab) {
            console.error('Could not find tab for pageReference', currentPageRef, 'looked in', allTabs);
            throw new Error(`Could not find tab for pageReference to set label "${label}"`);
        }

        return enclosingTab.tabId;
    };

    /**
     * Set a tab label and icon
     */
    setTabLabel = async (tabId, label, icon) => {
        console.log('setting tab label it', tabId);
        await this.invokeWorkspaceAPI('setTabLabel', { tabId, label });
        await this.invokeWorkspaceAPI('setTabIcon', {
            tabId: tabId,
            icon: icon,
            iconAlt: 'Tab Icon',
        });
    };

    isSubTab = async tabId => this.invokeWorkspaceAPI('isSubtab', { tabId });

    /**
     * Compare two page references to see if they're equal by looking at API name
     * and URL (which is in state.ws). Page refences are (apparently) unique every
     * time you get a reference to one, so we can't check "===" equality
     */
    arePageRefsEqual(p1, p2) {
        console.log(p1);
        console.log(p2);
        return (p1?.attributes?.apiName === p2?.attributes?.apiName && p1?.state?.ws === p2?.state?.ws);
    }

    invokeWorkspaceAPI = async (methodName, methodArgs = {}) => {
        return new Promise((resolve, reject) => {
            const apiEvent = new CustomEvent('internalapievent', {
                bubbles: true,
                composed: true,
                cancelable: false,
                detail: {
                    category: 'workspaceAPI',
                    methodName: methodName,
                    methodArgs: methodArgs,
                    callback: (err, response) => {
                        if (err) {
                            return reject(err);
                        }
                        return resolve(response);
                    },
                },
            });

            window.dispatchEvent(apiEvent);
        });
    };


    @wire(getRecord, {
        recordId: '$recordId',
        fields:[FACILITYID, FACILITYNAME, FACILITYADDRESS, CASENUMBER]
    }) wireuser({
        error,
        data
    }){
        if (error) {
            this.error = error;
            console.log('this.error');
            console.log(this.error);
        } else if (data) {
            console.log({data});
        }
    }

    @track changedParams = {};
    dynamicChangeInput(event){
        let fieldName = event.target.getAttribute('data-mappedname');
        this.changedParams[fieldName] = event.target.value;
    }

    @track physicians = [];
    @track loadingApiSearch = false;
    @api isFlow = false;
    executeSearch(){
        this.loadingApiSearch = true;

        queryPhysicians({
            parameters: this.changedParams, 
            recordId: this.recordId,
            isFlow: this.isFlow
        }).then(queriedPhysicians => {
            console.log({queriedPhysicians});

            this.physicians = queriedPhysicians;
            this.loadingApiSearch = false;
        }).catch(error => {
            console.log({error});

            const evt = new ShowToastEvent({
                title: 'Error searching Physicians:',
                message: error?.body?.message,
                variant: 'error',
            });
            this.dispatchEvent(evt);

            this.loadingApiSearch = false;
        });
    }

    @track lastClickEventDetails = {};
    logButtonClick(event){
        let recordid = event.target.getAttribute('data-recordid');

        let detail = { 
            recordid, 
            recorddata: this.physicians.find(fac => fac.RandomCode == recordid),
        };
        this.lastClickEventDetails = detail;

        let choosenPhysician = this.physicians.find(fac => fac.RandomCode == this.lastClickEventDetails.recordid);
        console.log(choosenPhysician);
        

        if(choosenPhysician.ActionName == 'Select Physician'){
            const event = new CustomEvent('selectedphysician', {detail: detail.recorddata, bubbles: true, composed: true});
            this.dispatchEvent(event); 
        } else if(choosenPhysician.ActionName == 'Open Physician'){
            this.openPhysician(choosenPhysician);
        } else {
            this.askConfirmationAction();
        }
    }

    linkPhysician(choosenPhysician){
        this.loadingApexAction = true;

        linkPhysician({
            caseId: this.recordId,
            physicianId: choosenPhysician.SalesforceID
        }).then(result => {
            console.log({result});
            this.loadingApexAction = false;
            
            this.showModal = false;

            const event = new CustomEvent('linkedphysician', {detail: { physicianData: { name: 'test' } }, bubbles: true, composed: true});
            this.dispatchEvent(event); 

            const evt = new ShowToastEvent({
                title: 'Success Linking Physician!',
                variant: 'success',
            });
            this.dispatchEvent(evt);

        }).catch(err => {
            console.log({err});
            this.loadingApexAction = false;

            const evt = new ShowToastEvent({
                title: 'Error Linking Physician:',
                message: err?.body?.message,
                variant: 'error',
            });
            this.dispatchEvent(evt);
        });
    }

    createPhysicianAndLinkPhysician(choosenPhysician){
        this.loadingApexAction = true;

        createAndLinkPhysician({
            caseId: this.recordId,
            physicianData: choosenPhysician
        }).then(result => {
            console.log({result});
            this.loadingApexAction = false;
            
            this.showModal = false;

            const event = new CustomEvent('createdphysician', {detail: { physicianData: { name: 'test' } }, bubbles: true, composed: true});
            this.dispatchEvent(event); 

            const evt = new ShowToastEvent({
                title: 'Success Creating Physician!',
                variant: 'success',
            });
            this.dispatchEvent(evt);

        }).catch(err => {
            console.log({err});
            this.loadingApexAction = false;

            const evt = new ShowToastEvent({
                title: 'Error Creating Physician:',
                message: err?.body?.message,
                variant: 'error',
            });
            this.dispatchEvent(evt);
        });
    }

    createPhysician(choosenPhysician){
        this.loadingApexAction = true;

        createPhysician({
            physicianData: choosenPhysician,
        }).then(result => {
            console.log({result});
            this.loadingApexAction = false;
            
            this.showModal = false;

            const evt = new ShowToastEvent({
                title: 'Success Creating Physician!',
                variant: 'success',
            });
            this.dispatchEvent(evt);

            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: result.Id,
                    objectApiName: 'Account',
                    actionName: 'view'
                },
            });

        }).catch(err => {
            console.log({err});
            this.loadingApexAction = false;

            const evt = new ShowToastEvent({
                title: 'Error Creating Physician:',
                message: err?.body?.message,
                variant: 'error',
            });
            this.dispatchEvent(evt);
        });
    }

    openPhysician(choosenPhysician){
        console.log({choosenPhysician});

        if (choosenPhysician.SalesforceID) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: choosenPhysician.SalesforceID,
                    objectApiName: 'Contact',
                    actionName: 'view'
                },
            });
        } else {
            const evt = new ShowToastEvent({
                title: 'No Salesforce Id found for this Physician!',
                variant: 'error',
            });
            this.dispatchEvent(evt);
        }
    }

    @track showModal = false;
    askConfirmationAction(){
        this.showModal = !this.showModal;
    }

    @track loadingApexAction = false;
    @track lastChoosenPhysician = {};
    confirmAction(){
        this.confirmActionDetails(this.lastClickEventDetails);
    }

    confirmActionDetails(detail){
        let choosenPhysician = this.physicians.find(fac => fac.RandomCode == detail.recordid);
        this.lastChoosenPhysician = choosenPhysician;

        console.log(this.recordId);
        

        if(choosenPhysician.SalesforceID){
            this.linkPhysician(choosenPhysician);
        } else if(this.recordId != null && this.recordId != ''){
            this.createPhysicianAndLinkPhysician(choosenPhysician);
        } else {
            this.createPhysician(choosenPhysician);
        }
    }
    cancelAction(){
        this.lastClickEventDetails = {};
        this.showModal = false;
    }


}
import { LightningElement, track, api, wire }                   from 'lwc';
import { NavigationMixin, CurrentPageReference }                from 'lightning/navigation';
import { ShowToastEvent }                                       from 'lightning/platformShowToastEvent';
import userId                                                   from '@salesforce/user/Id';
import { getRecord }                                            from 'lightning/uiRecordApi';
import { IsConsoleNavigation, getFocusedTabInfo, closeTab }     from 'lightning/platformWorkspaceApi';

import queryFacilities                                          from '@salesforce/apex/FacilityApiCalloutService.queryFacilities';
import linkFacility                                             from '@salesforce/apex/FacilitiesSearch.linkFacility';
import createFacility                                           from '@salesforce/apex/FacilitiesSearch.createFacility';
import createAndLinkFacility                                    from '@salesforce/apex/FacilitiesSearch.createAndLinkFacility';

import FACILITYID                                               from '@salesforce/schema/Case.Facility__c';
import FACILITYNAME                                             from '@salesforce/schema/Case.Facility__r.Name';
import FACILITYADDRESS                                          from '@salesforce/schema/Case.Facility_Address__c';
import CASENUMBER                                               from '@salesforce/schema/Case.CaseNumber';


export default class FacilitiesSearch extends NavigationMixin(LightningElement) {
    columns = [
        { label: 'Action',              type: 'button',                         initialWidth: 140,
            cellAttributes: { alignment: 'center' },
            typeAttributes: {
                buttonlabel: { fieldName: 'ActionName' },
                recordid: { fieldName: 'RandomCode' },
                recorddata: {
                    Name: { fieldName: 'Name' },
                    Id: { fieldName: 'Id' },
                },
            }
        },
        { label: 'Name',                fieldName: 'Name',                      type: 'text' },
        { label: 'Primary Taxonomy',    fieldName: 'NPPES_Primary_Taxonomy',    type: 'text', initialWidth: 200 },
        { label: 'Alternate Name',      fieldName: 'NPPES_AlternateName',       type: 'text' },
        { label: 'Alternate Taxonomy',  fieldName: 'NPPES_AlternateTaxonomy',   type: 'text', initialWidth: 200 },
        { label: 'Firm Type',           fieldName: 'Definitive_FirmType',       type: 'text', initialWidth: 140 },
        { label: 'Billing Street',      fieldName: 'BillingStreet',             type: 'text', initialWidth: 220 },
        { label: 'Billing City',        fieldName: 'BillingCity',               type: 'text', initialWidth: 140 },
        { label: 'Facility Id',         fieldName: 'Facility_Id',               type: 'text', initialWidth: 107 },
        { label: 'Facility NPI',        fieldName: 'Facility_NPI_Link',         type: 'url',  initialWidth: 107,
            typeAttributes: { 
                label: { fieldName: 'Facility_NPI' },
                target: '_blank' 
            }
        },
        { label: 'Quality Score',       fieldName: 'QualityScore',              type: 'text', initialWidth: 130 },
    ];

    @wire(CurrentPageReference)
    pageRef;

    @wire(IsConsoleNavigation)
    isConsoleNavigation;


    @track userId = userId;
    @api recordId;
    async connectedCallback() {
        if (this.recordId) {
            console.log('Has recordId');
        } else {
            console.log('Hasn\'t recordId');

            const tabId = await this.getEnclosingTabId(this.pageRef);
            this.setTabLabel(tabId, 'Facility Search', '');
        }
    }

    async closeTab() {
        if (!this.isConsoleNavigation) {
            return;
        }
        const { tabId } = await getFocusedTabInfo();
        await this.closeSpecificTab(tabId);
    }

    async closeSpecificTab(tabId) {
        await closeTab(tabId);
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
            this.error = error ; 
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

    @track facilities = [];
    @track loadingApiSearch = false;
    executeSearch(){
        this.loadingApiSearch = true;

        queryFacilities({
            parameters: this.changedParams, 
            recordId: this.recordId
        }).then(queriedFacilities => {
            console.log({queriedFacilities});

            this.facilities = queriedFacilities;
            this.loadingApiSearch = false;
        }).catch(error => {
            console.log({error});

            const evt = new ShowToastEvent({
                title: 'Error searching Facilities:',
                message: error?.body?.message,
                variant: 'error',
            });
            this.dispatchEvent(evt);

            this.loadingApiSearch = false;
        });
    }

    @track lastClickEventDetails = {};
    logButtonClick(event){
        this.lastClickEventDetails = event.detail;

        let choosenFacility = this.facilities.find(fac => fac.RandomCode == this.lastClickEventDetails.recordid);

        if(choosenFacility.ActionName == 'Open Facility'){
            this.openFacility(choosenFacility);
        } else {
            this.askConfirmationAction();
        }
    }

    linkFacility(choosenFacility){
        this.loadingApexAction = true;

        linkFacility({
            caseId: this.recordId,
            facilityId: choosenFacility.SalesforceID
        }).then(result => {
            console.log({result});
            this.loadingApexAction = false;
            
            this.showModal = false;

            const event = new CustomEvent('linkedfacility', {detail: { facilityData: { name: 'test' } }, bubbles: true, composed: true});
            this.dispatchEvent(event); 

            const evt = new ShowToastEvent({
                title: 'Success Linking Facility!',
                variant: 'success',
            });
            this.dispatchEvent(evt);

        }).catch(err => {
            console.log({err});
            this.loadingApexAction = false;

            const evt = new ShowToastEvent({
                title: 'Error Linking Facility:',
                message: err?.body?.message,
                variant: 'error',
            });
            this.dispatchEvent(evt);
        });
    }

    createFacilityAndLinkFacility(choosenFacility){
        this.loadingApexAction = true;

        createAndLinkFacility({
            caseId: this.recordId,
            facilityData: choosenFacility
        }).then(result => {
            console.log({result});
            this.loadingApexAction = false;
            
            this.showModal = false;

            const event = new CustomEvent('createdfacility', {detail: { facilityData: { name: 'test' } }, bubbles: true, composed: true});
            this.dispatchEvent(event); 

            const evt = new ShowToastEvent({
                title: 'Success Creating Facility!',
                variant: 'success',
            });
            this.dispatchEvent(evt);

        }).catch(err => {
            console.log({err});
            this.loadingApexAction = false;

            const evt = new ShowToastEvent({
                title: 'Error Creating Facility:',
                message: err?.body?.message,
                variant: 'error',
            });
            this.dispatchEvent(evt);
        });
    }

    createFacility(choosenFacility){
        this.loadingApexAction = true;

        createFacility({
            facilityData: choosenFacility,
        }).then(async result => {
            console.log({result});
            this.loadingApexAction = false;
            
            this.showModal = false;

            const evt = new ShowToastEvent({
                title: 'Success Creating Facility!',
                variant: 'success',
            });
            this.dispatchEvent(evt);


            const { tabId } = await getFocusedTabInfo();

            if (!this.recordId) {
                console.log('Hasn\'t recordId');

                this[NavigationMixin.Navigate]({
                    type: 'standard__objectPage',
                    attributes: {
                        objectApiName: 'Account',
                        actionName: 'home'
                    }
                });
    
                setTimeout(() => {
                    this[NavigationMixin.Navigate]({
                        type: 'standard__recordPage',
                        attributes: {
                            recordId: result.Id,
                            objectApiName: 'Account',
                            actionName: 'view'
                        },
                    });
    
                    setTimeout(async () => {
                        await this.closeSpecificTab(tabId);
                    }, 500);
                }, 500);
            }


        }).catch(err => {
            console.log({err});
            this.loadingApexAction = false;

            const evt = new ShowToastEvent({
                title: 'Error Creating Facility:',
                message: err?.body?.message,
                variant: 'error',
            });
            this.dispatchEvent(evt);
        });
    }

    openFacility(choosenFacility){
        // console.log({choosenFacility});
        
        // this[NavigationMixin.Navigate]({
        //     type: 'standard__recordPage',
        //     attributes: {
        //         recordId: '0016w00000pclCoAAI',
        //         objectApiName: 'Account',
        //         actionName: 'view'
        //     },
        // });

        console.log({choosenFacility});
        if (choosenFacility.SalesforceID) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: choosenFacility.SalesforceID,
                    objectApiName: 'Account',
                    actionName: 'view'
                },
            });
        } else {
            const evt = new ShowToastEvent({
                title: 'No Salesforce Id found for this Facility!',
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
    @track lastChoosenFacility = {};
    confirmAction(){
        let detail = this.lastClickEventDetails;
        console.log({detail});

        let choosenFacility = this.facilities.find(fac => fac.RandomCode == detail.recordid);
        this.lastChoosenFacility = choosenFacility;

        console.log(this.recordId);
        

        if(choosenFacility.SalesforceID){
            this.linkFacility(choosenFacility);
        } else if(this.recordId != null && this.recordId != ''){
            this.createFacilityAndLinkFacility(choosenFacility);
        } else {
            this.createFacility(choosenFacility);
        }
    }
    cancelAction(){
        this.lastClickEventDetails = {};
        this.showModal = false;
    }


}
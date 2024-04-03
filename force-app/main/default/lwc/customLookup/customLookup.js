import {api, LightningElement, track} from 'lwc';
// import apex method from salesforce module
import getPredefinedRecord from '@salesforce/apex/DepartmentMemberNewBtn.getPredefinedRecord';

export default class CustomLookupLwc extends LightningElement {
    // public properties with initial default values
    @api label = 'custom lookup label';
    @api placeholder = 'search...';
    @api iconName = 'standard:account';
    @api sObjectApiName = 'Account';
    @api defaultRecordId;
    @api accountId = '';
    @api lstResult; // to store list of returned records
    @api isPredefined;
    @track initialResults;
    isSearching = false;
    hasRecords = true;
    searchKey = ''; // to store input field value
    isSearchLoading = false; // to control loading spinner
    delayTimeout;
    selectedRecord = {}; // to store selected lookup record in object formate
    recordsOnTheBeginning;

    // initial function to populate default selected lookup record if defaultRecordId provided
    connectedCallback() {
        if (this.defaultRecordId) {
            getPredefinedRecord({predefinedRecordId: this.defaultRecordId, sObjectName: this.sObjectApiName})
                .then((result) => {
                    if (result) {
                        this.selectedRecord = result;
                        this.handleSelectRecordHelper(); // helper function to show/hide lookup result container on UI
                    }
                })
                .catch((error) => {
                    this.error = error;
                    this.selectedRecord = {};
                })
            this.hasRecords = !(this.lstResult);
        }
    }

    renderedCallback() {
        if (!this.isSearching) {
            this.initialResults = JSON.parse(JSON.stringify(this.lstResult));
        }
    }

// update searchKey property on input field change
    handleKeyChange(event) {
        this.lstResult = JSON.parse(JSON.stringify(this.initialResults));
        this.isSearchLoading = true;
        window.clearTimeout(this.delayTimeout);
        const searchKey = event.target.value;
        this.filterSearchResults(searchKey);
    }

    filterSearchResults(searchKey) {
        if (searchKey) {
            this.lstResult = this.lstResult.filter(record => record.Name.toLowerCase().includes(searchKey));
            this.isSearching = true;
            this.isSearchLoading = false;
            this.hasRecords = (this.lstResult.length !== 0);
        } else {
            this.lstResult = JSON.parse(JSON.stringify(this.initialResults));
            this.isSearchLoading = false;
        }
    }

    // method to toggle lookup result section on UI
    toggleResult(event) {
        const lookupInputContainer = this.template.querySelector('.lookupInputContainer');
        const clsList = lookupInputContainer.classList;
        const whichEvent = event.target.getAttribute('data-source');
        // eslint-disable-next-line default-case
        switch (whichEvent) {
            case 'searchInputField':
                clsList.add('slds-is-open');
                break;
            case 'lookupContainer':
                clsList.remove('slds-is-open');
                break;
        }
    }

    // method to clear selected lookup record
    handleRemove() {
        this.searchKey = '';
        this.selectedRecord = {};
        this.lookupUpdateHandler(''); // update value on parent component as well from helper function

        // remove selected pill and display input field again
        const searchBoxWrapper = this.template.querySelector('.searchBoxWrapper');
        searchBoxWrapper.classList.remove('slds-hide');
        searchBoxWrapper.classList.add('slds-show');

        const pillDiv = this.template.querySelector('.pillDiv');
        pillDiv.classList.remove('slds-show');
        pillDiv.classList.add('slds-hide');
        this.hasRecords = true;
    }

    // method to update selected record from search result
    handelSelectedRecord(event) {
        let objId = event.target.getAttribute('data-recid'); // get selected record Id
        this.selectedRecord = this.lstResult.find(data => data.Id === objId); // find selected record from list
        this.lookupUpdateHandler(this.selectedRecord); // update value on parent component as well from helper function
        this.handleSelectRecordHelper(); // helper function to show/hide lookup result container on UI
    }

    handleSelectRecordHelper() {
        this.template.querySelector('.lookupInputContainer').classList.remove('slds-is-open');

        const searchBoxWrapper = this.template.querySelector('.searchBoxWrapper');
        searchBoxWrapper.classList.remove('slds-show');
        searchBoxWrapper.classList.add('slds-hide');

        const pillDiv = this.template.querySelector('.pillDiv');
        pillDiv.classList.remove('slds-hide');
        pillDiv.classList.add('slds-show');
    }

// send selected lookup record to parent component using custom event
    lookupUpdateHandler(value) {
        const oEvent = new CustomEvent('lookupupdate',
            {detail: {selectedRecord: value}});
        this.dispatchEvent(oEvent);
    }
}
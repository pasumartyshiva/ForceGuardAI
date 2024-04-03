import {api, track, LightningElement} from 'lwc';
import getPredefinedRecord from '@salesforce/apex/CustomLookupFieldController.getPredefinedRecord';
import searchLookupData from '@salesforce/apex/CustomLookupFieldController.searchLookupData';

export default class CustomLookupLwc extends LightningElement {
    @api label = 'custom lookup label';
    @api placeholder = 'search...';
    @api iconName = 'standard:account';
    @api sObjectApiName = 'Account';
    @api defaultRecordId;
    @api lstResult; // to store list of returned records
    @api isPredefined;
    @api isRequired = false;
    hasRecords = true;
    searchKey = ''; // to store input field value
    isSearchLoading = false; // to control loading spinner
    delayTimeout;
    selectedRecord = {}; // to store selected lookup record in object format

    notFoundLabel = 'No Records Found...';

    @track isValueSelected = !!(this.defaultRecordId);
    @track showSelectResult = false;

    connectedCallback() {
        if (this.defaultRecordId) {
            getPredefinedRecord(
                {
                    predefinedRecordId: this.defaultRecordId,
                    sObjectApiName: this.sObjectApiName
                })
                .then((result) => {
                    if (result) {
                        this.selectedRecord = result;
                        this.handleSelectRecordHelper();
                    }
                })
                .catch((error) => {
                    this.error = error;
                    this.selectedRecord = {};
                })
            this.hasRecords = !(this.lstResult);
        }
    }

    handleKeyChange(event) {
        this.isSearchLoading = true;
        this.searchKey = event.target.value;

        searchLookupData(
            {
                searchKey: this.searchKey,
                sObjectApiName: this.sObjectApiName
            })
            .then((result) => {
                if (result) {
                    console.log('data ', result)
                    this.hasRecords = result.length !== 0;
                    this.lstResult = JSON.parse(JSON.stringify(result));
                }
            })
            .catch((error) => {
                this.error = error;
                this.selectedRecord = {};
            })
            .finally(() => {
                this.isSearchLoading = false;
            })
    }

    showSelectedResults() {
        this.showSelectResult = true;
    }

    hideSelectedResults() {
        this.showSelectResult = false;
    }

    // method to clear selected lookup record
    handleRemove() {
        this.searchKey = '';
        this.selectedRecord = {};
        this.lookupUpdateHandler(''); // update value on parent component as well from helper function
        this.isValueSelected = false;
    }

    // method to update selected record from search result
    handleSelectedRecord(event) {
        let objId = event.target.getAttribute('data-recid'); // get selected record Id
        this.selectedRecord = this.lstResult.find(data => data.Id === objId); // find selected record from list
        this.lookupUpdateHandler(this.selectedRecord); // update value on parent component as well from helper function
        this.isValueSelected = true;
    }

    // send selected lookup record to parent component using custom event
    lookupUpdateHandler(value) {
        const oEvent = new CustomEvent(
            'lookupupdate',
            {detail: {selectedRecord: value}}
        );
        this.dispatchEvent(oEvent);
    }
}
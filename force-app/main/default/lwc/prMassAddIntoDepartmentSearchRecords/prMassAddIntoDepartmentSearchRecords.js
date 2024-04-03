import { LightningElement, api, track } from 'lwc';
import searchRecords from '@salesforce/apex/MassAddIntoDepartmentController.searchRecords';

export default class PrMassAddIntoDepartmentSearchRecords extends LightningElement {
    @api records;
    @api accountId;

    SEARCH_DELAY = 300; // Wait 300 ms after user stops typing then, peform search
    MIN_SEARCH_LENGTH = 2;

    // Search related
    @track searchResults;
    searchTerm = '';
    cleanSearchTerm = '';
    searchLookupText;
    searchThrottlingTimeout;
    lookupLoading = false;
    noResults = false;
    helpTextBody = 'To search by name, enter First and Last Name only.  Searching with a middle initial will not return results.';

    connectedCallback() {
        // Setting the message displayed in the event where a search is done and no results are returned
        this.searchLookupText = 'You can search for Contacts by name, npi, or associated Account name.';
    }

    // Search Related functions
    handleInput(event) {
        this.updateSearchTerm(event.target.value);
    }
    updateSearchTerm(newSearchTerm) {
        this.searchTerm = newSearchTerm;
        // Compare clean new search term with current one and abort if identical
        const newCleanSearchTerm = newSearchTerm.trim().replace(/\*/g, '').toLowerCase();
        if (this.cleanSearchTerm === newCleanSearchTerm) {
            return;
        }
        // Save clean search term
        this.cleanSearchTerm = newCleanSearchTerm;

        // Ignore search terms that are too small and reset the searching
        if (newCleanSearchTerm.length <= this.MIN_SEARCH_LENGTH) {
            this.stopSearch();
            return;
        }
        // Apply search throttling (prevents search if user is still typing)
        if (this.searchThrottlingTimeout) {
            clearTimeout(this.searchThrottlingTimeout);
        }

        this.searchThrottlingTimeout = setTimeout(() => {
            // Send search event if search term is long enougth
            if (this.cleanSearchTerm.length >= this.MIN_SEARCH_LENGTH) {
                // Display spinner until results are returned
               this.startSearch();
               console.log('looking for accountId = ' + this.accountId);
               searchRecords({ searchTerm: this.cleanSearchTerm, accountId: this.accountId })
                .then(results => {
                    if (results && results.length > 0) {
                        this.noResults = false;
                        this.newRowsForResult(results);
                    } else {
                        this.noResults = true;
                    }
                })
                .catch(error => {
                    console.error(error);
                    // this.resetSearch();
                })
                .finally(() => {
                    this.lookupLoading = false;
                })
            }
            this.searchThrottlingTimeout = null;
        }, this.SEARCH_DELAY);
    }

    // Create new results rows based on the search results
    newRowsForResult(results) {
        this.searchResults = [];
        var helper = this;
        console.log('results are ' + JSON.stringify(results, null, 2));
        console.table(results);
        // Creating a table row for Contacts
        results.forEach(result => {
            var row = {};
            row.Id = result.Id;
            row.Name = result.Name;
            row.NPI = result.NPI__c;
            if (result.Account) {
                row.AccountName = result.Account.Name;
            }
            row.Selected = helper.checkAlreadySelected(result.Id);
            helper.searchResults.push(row);
        });
    }

    // Checks if the row is already a selected record
    checkAlreadySelected(recordId) {
        console.log('checkAlreadySelected');

        if (this.records.findIndex(record => record.Id == recordId) >= 0)
            return true;
        return false;
    }

    // Start the Search loading
    startSearch() {
        this.lookupLoading = true;
    }

    // Cancel the search and resets the search bar
    cancelSearch() {
        this.searchTerm = '';
        this.stopSearch();
    }
    stopSearch() {
        this.lookupLoading = false;
        this.searchResults = null;
    }

    // Makes a row selected and dispatch the selection/deletion
    selectRecord(event) {
        const recordId = event.target.dataset.id;
        const checked = event.target.checked;
        let record = this.searchResults.find(record => record.Id == recordId);
        record.Selected = checked;
        // Parent component takes care of the logic
        let customEvent;
        if (checked) {
            customEvent = new CustomEvent('selectrecord', { detail: JSON.stringify(record) });
        } else {
            customEvent = new CustomEvent('deleterecord', { detail: JSON.stringify(record) });
        }
        this.dispatchEvent(customEvent);
    }

    // Method called by the Parent component 
    @api tryDeselectRecord(recordId) {
        console.log('trying to deselect ' + recordId);
        if (this.searchResults) {
            this.searchResults.forEach(record => {
                console.log('Deselect: checking ' + JSON.stringify(record, null, 2));
                if (record.Id === recordId && record.Selected == true) {
                    console.log('found element to deselect');
                    record.Selected = false;
                }
            });
        }
    }
}
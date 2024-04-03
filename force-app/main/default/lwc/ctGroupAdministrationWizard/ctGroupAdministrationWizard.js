import {api, LightningElement, track} from 'lwc';
import ApexCalloutServiceSingleton from 'c/ctApexCalloutService'
import {CtNotification} from 'c/ctUtil';

export default class CtGroupAdministrationWizard extends LightningElement {

    @api recordId;
    @track isAdvanced = false;
    @track isBasic = false;
    @track isLoading = false;
    @track isEditAccess = false;

    isTerritorySelection = true;

    handleChange() {
        this.isAdvanced = !this.isAdvanced;
    }

    openAdvanced() {
        this.isBasic = false;
        this.isAdvanced = true;
    }

    openBasic() {
        this.isAdvanced = false;
        this.isBasic = true;
    }

    connectedCallback() {
        this.isLoading = true;
        ApexCalloutServiceSingleton.executeAction({
            actionName: 'CT_GroupingRuleCreationCmpActionPackage.GetGroupingRuleItemsAndSObjectInfo',
            requestData: {recordId: this.recordId}
        })
            .then(response => {
                if (response.isSuccess) {
                    this.isEditAccess = response.result.isEditAccess;
                } else if (response.errorMessage) {
                    this.showNotification('', response.errorMessage, CtNotification.TYPE.error);
                }
            })
            .catch(err => {
                console.error(err);
            })
            .finally(() => {
                this.isLoading = false;
            })
    }

    selectSObjectFromTerritory() {
        const previewTable = this.template.querySelector('c-ct-object-group-preview-table');
        previewTable.getSObjectFromTerritories();
    }
}
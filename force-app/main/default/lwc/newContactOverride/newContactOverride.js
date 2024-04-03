import { LightningElement, wire, api } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import { getObjectInfo } from "lightning/uiObjectInfoApi";
import CONTACT_OBJECT from "@salesforce/schema/Contact";
import getDuplicateContactsWithNames from "@salesforce/apex/DuplicateDetectionHelper.getDuplicateContactsWithNames";

export default class NewContactOverride extends NavigationMixin(
  LightningElement
) {
  _currentStep = 1;
  recordTypeInfo = [];
  selectedRecordTypeId;
  formSubmitted = false;
  @api
  accountId;
  createdContact = false;
  duplicateRecordIds;
  duplicateRecordResults;
  @api layoutNamesByRtIdsInString;

  @wire(getObjectInfo, { objectApiName: CONTACT_OBJECT })
  wiredRecordType({ error, data }) {
    if (data) {
      this.recordTypeInfo = Object.values(data.recordTypeInfos);
    } else {
      console.error(error);
    }
  }

  get recordTypeOptions() {
    return this.recordTypeInfo
      .filter((rt) => {
        return rt.name !== "Master" && rt.available;
      })
      .map((rt) => {
        return { label: rt.name, value: rt.recordTypeId };
      });
  }
  get npiToolRecordTypeIds() {
    return this.recordTypeInfo.filter((rt) => {
      return rt.name === "Provider" || rt.name === "Fellows";
    });
  }
  get showNPISearch() {
    return (
      this.selectedRecordTypeId != null &&
      this.npiToolRecordTypeIds.some((rt) => {
        return rt.recordTypeId == this.selectedRecordTypeId;
      })
    );
  }
  get currentStep() {
    return this._currentStep + "";
  }
  get showRecordTypeSelection() {
    return this._currentStep === 1;
  }
  get showCreateContact() {
    return this._currentStep === 2 || this._currentStep === 3;
  }
  get nextButtonLabel() {
    return this._currentStep === 1 || !this.showNPISearch ? "Next" : "Search";
  }
  get showPrev() {
    return this._currentStep != 1;
  }

  handleRecordTypeSelected(event) {
    this.selectedRecordTypeId = event.detail.value;
  }

  handleNext(event) {
    if (this.showCreateContact && !this.showNPISearch && !this.formSubmitted) {
      this.template
        .querySelector("lightning-record-form")
        .submit(event.detail.fields);
    } else {
      if (this.showNPISearch && this._currentStep === 2) {
        this.template.querySelector("c-npi-search").submitProvider();
      } else if (this.showNPISearch && this._currentStep === 3) {
        this.template.querySelector("c-npi-search").searchForAccounts();
      } else {
        this._currentStep = this._currentStep + 1;
      }
    }
  }

  handlePrev() {
    if (this._currentStep === 3 && this.showNPISearch) {
      this.template.querySelector("c-npi-search").handleCloseBAForm();
    }
    this._currentStep = this._currentStep === 1 ? 1 : this._currentStep - 1;
  }

  handleFormSuccess(event) {
    this.formSubmitted = true;
    this.createdContact = true;
    this.recordId = event.detail.id;
  }

  handleStandardFormError(event) {
    event.preventDefault();
    this.duplicateRecordResults = [];
    this.duplicateRecordIds = [];
    const errors = event.detail;
    if (errors.output.errors) {
      errors.output.errors.forEach((fieldError) => {
        if (fieldError.errorCode === "DUPLICATES_DETECTED") {
          this.duplicateRecordIds =
            fieldError.duplicateRecordError.matchResults.flatMap(
              (duplicateRule) => {
                return duplicateRule.matchRecordIds;
              }
            );
        }
      });
    }

    if (this.duplicateRecordIds.length > 0) {
      getDuplicateContactsWithNames({
        contactIds: this.duplicateRecordIds
      }).then((duplicateResults) => {
        this.duplicateRecordResults = duplicateResults;
      });
    }
    this.formSubmitted = false;
  }

  handleCustomFormError(event) {
    event.preventDefault();
    this.duplicateRecordResults = [];
    this.duplicateRecordIds = event.detail.duplicateIds;

    if (this.duplicateRecordIds.length > 0) {
      getDuplicateContactsWithNames({
        contactIds: this.duplicateRecordIds
      }).then((duplicateResults) => {
        this.duplicateRecordResults = duplicateResults;
      });
    }
    this.formSubmitted = false;
  }

  handleProviderSelected() {
    this._currentStep = 3;
  }

  handleProviderSaved(event) {
    this.createdContact = true;
    this.recordId = event.detail;
  }

  resetSearch() {
    this._currentStep = 1;
    this.selectedRecordTypeId = null;
    this.formSubmitted = false;
    this.recordId = null;
    this.createdContact = false;
  }

  closeQuickAction() {
    this.resetSearch();
    this.dispatchEvent(new CustomEvent("close"));
  }

  viewCreatedContact() {
    let recordId = this.recordId;
    window.open('/' + recordId, '_top');
   /* this[NavigationMixin.Navigate](
      {
        type: "standard__recordPage",
        attributes: {
          recordId: recordId,
          objectApiName: "Contact",
          actionName: "view"
        }
      },
      true
    );*/
    this.resetSearch();
  }
}
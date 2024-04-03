import {api, LightningElement} from 'lwc';

export default class CustomInputField extends LightningElement {

    @api apiName = '';
    @api fieldLabel = '';
    @api value;
    @api inputType = '';
    @api isRequired = false;
    @api isReadOnly = false;
    @api picklistOptionsLabelByValues = {};
    @api referenceData = {};
    _picklistOptions = [{label: '--None--', value: ''}];

    address = {
        city: "",
        country: "",
        postalCode: "",
        street: ""
    };

    connectedCallback() {
        if (this.isPicklist || this.isMultiPicklist) {
            this.setPicklistOptions();
        }
    }

    setPicklistOptions() {
        for (let key in this.picklistOptionsLabelByValues) {
            this._picklistOptions.push(
                {
                    value: key,
                    label: this.picklistOptionsLabelByValues[key]
                }
            );
        }
    }

    get isUrl() {
        return this.inputType === 'URL';
    }

    get isDatetime() {
        return this.inputType === 'DATETIME';
    }

    get isDate() {
        return this.inputType === 'DATE';
    }

    get isEmail() {
        return this.inputType === 'EMAIL';
    }

    get isPhone() {
        return this.inputType === 'PHONE';
    }

    get isDouble() {
        return this.inputType === 'DOUBLE';
    }

    get isString() {
        return this.inputType === 'TEXTAREA' || this.inputType === 'STRING';
    }

    get isBoolean() {
        return this.inputType === 'BOOLEAN';
    }

    get isPicklist() {
        return this.inputType === 'PICKLIST';
    }

    get isMultiPicklist() {
        return this.inputType === 'MULTIPICKLIST';
    }

    get isAddress() {
        return this.inputType === 'ADDRESS';
    }

    get isReference() {
        return this.inputType === 'REFERENCE';
    }

    handleChange(event) {
        if (this.isAddress) {
            this.value = this.address;
        } else if (this.isBoolean) {
            if (this.value !== undefined) {
                this.value = !this.value;
            } else {
                this.value = true;
            }
        } if (this.isReference) {
            this.value = event.detail.selectedRecord.Id;
        } else {
            this.value = event.target.value;
        }

        const changeValueEvent = new CustomEvent('valuechange', {
            detail: {
                apiName: this.apiName,
                value: this.value
            }
        });
        this.dispatchEvent(changeValueEvent);
    }

    showMultiselectModal(event) {
        const customModal = this.template.querySelector('c-ct-custom-modal');
        if (customModal) {
            customModal.showModal();
        }
    }

    hideMultiselectModal() {
        const customModal = this.template.querySelector('c-ct-custom-modal');
        if (customModal) {
            customModal.hideModal();
        }
        this.handleChange();
    }
}
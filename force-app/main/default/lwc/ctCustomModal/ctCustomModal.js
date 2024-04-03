import {LightningElement, api} from 'lwc';

export default class CtCustomModal extends LightningElement {
    @api modalClass = "slds-modal slds-fade-in-open slds-modal_large";

    modalIsVisible = false;

    @api showModal() {
        this.modalIsVisible = true;
    }

    @api hideModal() {
        this.modalIsVisible = false;
    }
}
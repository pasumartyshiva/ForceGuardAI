import { LightningElement, api, track } from 'lwc';

export default class CustomToastMessenger extends LightningElement {
    @track title = 'Sample Title';
    @track message = 'Sample Message';
    @track variant = 'error';
    @track notificationPositionClass = 'slds-notify_container';
    @track toastWrapper = 'toast-wrapper';
    @api autoCloseTime = 5000;
    @api autoClose = false;
    @api autoCloseErrorWarning = false;
    @track showCloseButton = true;

    variantOptions = [
        { label: 'error', value: 'error' },
        { label: 'warning', value: 'warning' },
        { label: 'success', value: 'success' },
        { label: 'info', value: 'info' },
    ];

    @api
    displayCloseButton() {
        this.showCloseButton = true;
    }

    @api
    enableCustomStyle() {
        this.notificationPositionClass = '';
        this.toastWrapper = '';
        this.template.querySelector('[role="status"]').classList.add('custom-style');
    }

    @api setShowCloseButton(showCloseButton){
        this.showCloseButton = showCloseButton;
    }

    @api
    showCustomNotice(title, message, variant, notificationPositionClass) {
        this.title = title;
        this.message = message;
        this.variant = variant;
        this.showCloseButton = true;

        if (notificationPositionClass === 'inside') {
            this.notificationPositionClass = '';
        }
        
        const toastModel = this.template.querySelector('[data-id="toastModel"]');
        toastModel.className = 'slds-show';

        if(variant === 'info')
            this.showCloseButton = false;
        
        if(this.autoClose)
            if( (this.autoCloseErrorWarning && this.variant !== 'success') || this.variant === 'success' || this.variant === 'info') {
                // eslint-disable-next-line @lwc/lwc/no-async-operation, @locker/locker/distorted-window-set-timeout
                this.delayTimeout = setTimeout(() => {
                    const toastItem = this.template.querySelector('[data-id="toastModel"]');
                    toastItem.className = 'slds-hide';
                }, this.autoCloseTime);
                
        }
    }

    closeModel() {
        const toastModel = this.template.querySelector('[data-id="toastModel"]');
        toastModel.className = 'slds-hide';
    }

    get mainDivClass() { 
        return 'slds-notify slds-notify_toast slds-theme_'+this.variant;
      }

    get messageDivClass() { 
        return 'slds-icon_container slds-icon-utility-'+this.variant+' slds-icon-utility-success slds-m-right_small slds-no-flex slds-align-top';
    }
    get iconName() {
        return 'utility:'+this.variant;
    }

    @api closeToast(){
        this.closeModel();
    }
}
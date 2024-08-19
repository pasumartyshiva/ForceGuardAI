/**
 * Created by carljudge on 08.05.2024.
 */

import {LightningElement, api} from 'lwc';
import {NavigationMixin} from 'lightning/navigation';
import getDevicePortalUrl from '@salesforce/apex/GetDeviceData.getDevicePortalUrl';

export default class DeviceDataPortalLink extends NavigationMixin(LightningElement) {
    @api recordId;
    showSpinner = false;

    async openPortal() {
        this.showSpinner = true;
        try {
            const portalUrl = await getDevicePortalUrl({accountId: this.recordId});
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: portalUrl
                }
            });
        } catch(err) {
            console.log(err.body.message);
        } finally {
            this.showSpinner = false;
        }
    }
}
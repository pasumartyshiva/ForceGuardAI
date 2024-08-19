/**
 * Created by carljudge on 08.05.2024.
 */

import {LightningElement, api} from 'lwc';
import {NavigationMixin} from 'lightning/navigation';
import getDeviceDataUrl from '@salesforce/apex/GetDeviceData.getDeviceDataUrl';

export default class DeviceDataPortalLink extends NavigationMixin(LightningElement) {
    @api recordId;
    showSpinner = false;

    async openDeviceData() {
        console.log(this.recordId);
        this.showSpinner = true;
        try {
            const dataUrl = await getDeviceDataUrl({recordId: this.recordId});
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: dataUrl
                }
            });
        } catch(err) {
            console.log(err.body.message);
        } finally {
            this.showSpinner = false;
        }
    }
}
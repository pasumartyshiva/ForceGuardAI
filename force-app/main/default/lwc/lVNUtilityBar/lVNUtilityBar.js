import { LightningElement, wire } from 'lwc';
import getExternalExceptionsUrl from '@salesforce/apex/ExceptionsController.getExternalExceptionsUrl';

export default class LVNUtilityBar extends LightningElement {
	lvnUrl;
	lvnError; 
	hasError = false; 
	@wire(getExternalExceptionsUrl)
	wiredURL({error, data}) {
        if (error) {
			this.hasError = true; 
			this.lvnError = error.body.message;
        } else if (data) {
            this.lvnUrl = data; 
        }
    } 

	windowHeight = '100%';
	connectedCallback() {
		const queryString = window.location.search;
		const urlParams = new URLSearchParams(queryString);
		if(urlParams.get('0.windowed')) {
			this.windowHeight = screen.height - 200;
		}
	}
}
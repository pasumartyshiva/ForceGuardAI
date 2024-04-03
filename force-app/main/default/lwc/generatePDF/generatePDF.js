import attachVFPageAsPDF from '@salesforce/apex/GeneratePDFController.attachVFPageAsPDF';
import { LightningElement,api,wire } from 'lwc';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import {getRecord } from 'lightning/uiRecordApi';
import NAME from '@salesforce/schema/Business_Plan__c.Name';
 
export default class GeneratePDF extends LightningElement {
	@api recordId; 
	recordName; 

	@wire(getRecord, { recordId: '$recordId', fields: [NAME] })
    wiredRecord({error,data}){
		if(data){
			this.recordName = data.fields.Name.value;
		}else{
			console.error(error); 
		}
	}

	get iframeURL(){
		return '/apex/BusinessPlan?id=' + this.recordId; 
	}

	generateDocument(){
		attachVFPageAsPDF({
			recordToAttachId:this.recordId, 
			vfURL:this.iframeURL, 
			desiredFileName:'Business Plan: ' + this.recordName, 
			description:'Business Plan'
		}).then(()=>{
			this.showModal = false; 
			this.dispatchEvent(new ShowToastEvent({
				title: 'Document generated',
				message: 'Successfully saved businessPlan document.',
				variant: 'success'
			}));  
			this.dispatchEvent(new CustomEvent('refreshview', {}));
		}).catch(error=>{
			console.error(error);
			this.dispatchEvent(new ShowToastEvent({
				title: 'Document error',
				message: error.body.message,
				variant: 'error'
			}));
		});
	}

	closeModal(){
		this.dispatchEvent(new CustomEvent('close', {})); 
	}

}
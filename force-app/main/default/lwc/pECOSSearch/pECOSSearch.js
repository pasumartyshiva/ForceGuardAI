import { LightningElement,track,api } from 'lwc';
import fetchAPIData from '@salesforce/apex/VerifyPECOSCtrl.fetchAPIData';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class ModalDemoInLWC extends LightningElement {
    isShowModal = false;
    @api recordId;
    //NPIFieldValue = NPIField;
    showModalBox() {  
        this.isShowModal = true;
    }

    hideModalBox() {  
        this.isShowModal = false;
    }
    
    fetchDataFromAPI(){
         console.log('>>>>>>>>>>>>3=',this.recordId);
        fetchAPIData({recordIdData:this.recordId}).then(result=>{
            console.log('>>>>>>>>>>result=',result);
            if(result != null && result == 'Success'){
                console.log('Success');
                this.showToast('Data Updated Successfully','success');
              
              setTimeout(() => {
                  eval("$A.get('e.force:refreshView').fire();");
                }, 100);   
            }else{
                this.showToast(result,'error');
                 setTimeout(() => {
                  eval("$A.get('e.force:refreshView').fire();");
                }, 100); 
            }
        })
    }
    showToast(message,varientdata) {
    const event = new ShowToastEvent({
        message: message,
        variant: varientdata,
        mode: 'dismissable'
    });
    this.dispatchEvent(event);
}
}
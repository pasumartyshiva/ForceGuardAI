import { LightningElement,api,wire,track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
//import Patient_Management_Field from '@salesforce/schema/Account.Patient_Management__c';
//import Asset_Recovery_Field from '@salesforce/schema/Account.Asset_Recovery__c';
//import Auth_Log_Field from '@salesforce/schema/Account.Auth_Log__c';
//import Brightree_LV_Field from '@salesforce/schema/Account.Brightree_LV__c';
//import Brightree_Dx_Field from '@salesforce/schema/Account.Brightree_Dx__c';
import PatMan_ID_Field from '@salesforce/schema/Account.PatMan_ID__c';
import LvBT_ID_Field from '@salesforce/schema/Account.BrightreePTKeyLV__c';
import CDxBT_ID_Field from '@salesforce/schema/Account.BrightreePTKey__c';


//const FIELDS = [Patient_Management_Field,Asset_Recovery_Field];
//const FIELDS = [Patient_Management_Field,Asset_Recovery_Field,Auth_Log_Field,Brightree_Dx_Field,Brightree_LV_Field,PatMan_ID_Field,LvBT_ID_Field,CDxBT_ID_Field];
const FIELDS = [PatMan_ID_Field,LvBT_ID_Field,CDxBT_ID_Field];
export default class LegacylinkComponent extends LightningElement {
    @api recordId;
    @track pMVal;
    @track alVal;
    @track arVal;
    @track lvVal; 
    @track dxVal;

    @track pmVal1;
    @track patManId;
    @track btCdxId;
    @track bTLvId;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    accountRecord({ error, data }) {
        if (data) {
            this.patManId = data.fields.PatMan_ID__c.value;
            this.bTLvId = data.fields.BrightreePTKeyLV__c.value;
            this.btCdxId = data.fields.BrightreePTKey__c.value;

            if(this.patManId != null){
                this.alVal ="https://wcdnet-stage.lifecor.com/wcd/authreport.asp?id=" + this.patManId;
                this.pMVal = "http://patientmanagement-stage.zoll-lifevest.com/Patient/PatientProfile?patientId=" + this.patManId;
                this.arVal = "https://assetrecovery-stage.zoll-lifevest.com/AssetRecoveryDashboard/patients/" + this.patManId;
            }
            if(this.bTLvId != null){
                this.lvVal = "https://brightree.net/F1/0210/ZollConvSandbox/Patient/frmPatientSummary.aspx?PatientKey=" + this.bTLvId + "&Edit=0&ShowAck=1";
            }
            if(this.btCdxId != null){
                this.dxVal = "https://brightree.net/F1/0210/ZollSBX/Patient/frmPatientSummary.aspx?PatientKey=" + this.btCdxId +  "&Edit=0&ShowAck=1";
            }

            /* Jian Liu : 8/10/24: Comment out Fjay's code as we will not need those fields for this ticket
            if(data.fields.Auth_Log__c.value!=null){
            this.alVal = data.fields.Auth_Log__c.value;
            }
            if(data.fields.Asset_Recovery__c.value!=null){
            this.arVal = data.fields.Asset_Recovery__c.value;
            }
             if(data.fields.Brightree_LV__c.value!=null){
            this.lvVal = data.fields.Brightree_LV__c.value;
            }
            if(data.fields.Brightree_Dx__c.value!=null){
            this.dxVal = data.fields.Brightree_Dx__c.value;
            }
            */
        } 
        else if (error) {
            console.log(error);
        }
    }

}
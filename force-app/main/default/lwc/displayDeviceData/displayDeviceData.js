import { LightningElement,track,api,wire } from 'lwc';
import getBaselineData from '@salesforce/apex/displayDeviceDataController.getBaselineData';
import getOrderDetails from '@salesforce/apex/displayDeviceDataController.getOrderDetails';
export default class DisplayDeviceData extends LightningElement {

    @api assets;
    @api wcdPatientNumber;
    @api reimbursementPatientId;
    @api salesforcePatientId;
    deviceDetails;
    selectedSerialNumber;
    response = null;
    loaded = true;
    selectedAssetId;
    
    
    get energy1Match(){
        if(this.orderDetails){
        return this.orderDetails?.Energy1_Joules__c != this.response.monitorInfo?.pulse1Energy ? 'highlighted-text' : '';
        }
        else{
            return '';
        }
    }

    get energy2Match(){
        if(this.orderDetails){
        return this.orderDetails?.Energy2_Joules__c != this.response.monitorInfo?.pulse2Energy ? 'highlighted-text' : '';
        
        }
        else{
            return '';
        }
    }

    get energy3Match(){
        if(this.orderDetails){
        return this.orderDetails?.Energy3_Joules__c != this.response.monitorInfo?.pulse3Energy ? 'highlighted-text' : '';
        }
        else{
            return '';
        }
    }

    get energy4Match(){
        if(this.orderDetails){
        return this.orderDetails?.Energy4_Joules__c != this.response.monitorInfo?.pulse4Energy ? 'highlighted-text' : '';
        }
        else{
            return '';
        }
    }

    get energy5Match(){
        if(this.orderDetails){
        return this.orderDetails?.Energy5_Joules__c != this.response.monitorInfo?.pulse5Energy ? 'highlighted-text' : '';
        }
        else{
            return '';
        }
    }

    get vtRateMatch(){
        if(this.orderDetails){
        return this.orderDetails?.VT_Heart_Rate_BPM__c != this.response.monitorInfo?.vtRateThresh ? 'highlighted-text' : '';
        }
        else{
            return '';
        }
    }

    get vfRateMatch(){
        if(this.orderDetails){
        return this.orderDetails?.VF_Heart_Rate_BPM__c != this.response.monitorInfo?.vfRateThresh ? 'highlighted-text' : '';
        }
        else{
            return '';
        }
    }

    get isCDx(){
        if(this.orderDetails){
        return this.orderDetails?.Service_Type__c !='LifeVest' ? true : false
        }
        else{
            return false;
        }
    }


    
    handleSectionToggle(event){
        this.response = null;
        this.orderDetails = null;
        this.selectedSerialNumber = event.detail.openSections;
        this.getOrderDetails();
        this.fetchDevicesData();
        console.log(JSON.stringify(this.orderDetails));
        
    }

    fetchDevicesData(){

        if(!this.wcdPatientNumber){
            this.response = null;
        }
        else{
        this.loaded = false;
        getBaselineData({
            monitorSerialNumber: this.selectedSerialNumber,
            wcdPatientNumber: this.wcdPatientNumber,
            reimbursementPatientId: this.reimbursementPatientId,
            salesforcePatientId: this.salesforcePatientId
        })
        .then(result => {
            // Handle successful response
            this.response = result;
            this.loaded = true
            console.log('Response: ', JSON.stringify(this.response));
            if(this.response.patientInfo ==null){
                this.response = null;
            }
        })
        .catch(error => {
            // Handle error
            this.response = null;
            this.loaded = true
            console.error('Error: ', error);
        });
    }
    }

    getOrderDetails(){

        getOrderDetails({
            serialNumber: this.selectedSerialNumber,
            patientId: this.salesforcePatientId
        })
        .then(result => {
            // Handle successful response
            this.orderDetails = result;
            console.log('orderDetails: ', JSON.stringify(this.orderDetails));
        })
        .catch(error => {
            // Handle error
            this.loaded = true
            console.error('Error: ', error);
        });
        
    }
    }
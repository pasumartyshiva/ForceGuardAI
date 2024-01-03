import { LightningElement, api, track, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';

export default class DataQualityGauge extends LightningElement {
    @api recordId;
    @api LWCTitle;
    @api simpleIcon;
    @api simpleHelpText;
    @api currentValueField;
    @api cardStyles;
    @api backgroundColor;
    @api txtAlign;
    @api percentWidth;
    @api fontSize;
    @api fontColor;

    _objectApiName;

    @track showUnavailable=false;
    @track currentField;
    @track currentValue;
    @track fieldValueOutput;

    @api get objectApiName() { //this part makes the component object agnostic
        return this._objectApiName;
    }
    set objectApiName(apiName) {
        this._objectApiName = apiName;
    }
    connectedCallback(){ // makes sure all of the properties provided in the meta.xml file are available before attempting to get the record details
        this.fields = [ this._objectApiName + ".Id"];
        if(this.currentValueField != undefined) {
            this.currentField = this._objectApiName + "." + this.currentValueField;
            this.fields.push(this.currentField);
        }
        if(this.maxValueField != undefined) {
            this.maxField = this._objectApiName + "." + this.maxValueField;
            this.fields.push(this.maxField);
        }
    }

    @wire(getRecord, { recordId:'$recordId', fields: '$fields' })
    loadFields({error, data}){
        if(error){
            this.showUnavailable = true;
            console.log('error', JSON.parse(JSON.stringify(error)));
        }else if(data){
            this.showUnavailable = false;
            getFieldValue(data, this.currentField) != null ? this.currentValue = getFieldValue(data, this.currentField) : this.currentValue = '';
            console.log("from the wire for simpleBigText: currentValue: " + this.currentValue);
            this.cardStyles = "background-color: " + this.backgroundColor + "; text-align: " + this.txtAlign + "; width: " + this.percentWidth + "%; font-size:" + this.fontSize + ";";
            this.textStyles = "padding: 0 20px; color: " + this.fontColor + ";";
            this.fieldValueOutput = this.currentValue;
        }
    }


}
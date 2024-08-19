import { LightningElement, track, api } from 'lwc';

export default class popover extends LightningElement {
    @api buttonlabel = 'botaoclicado';
    @api recordid;
    @api recorddata;

    buttonclick(event){
        try {
            let detail = { 
                recordid: this.recordid, 
                recorddata: this.recorddata 
            };
            console.log(this.recordid);
            
            const event = new CustomEvent('buttondata', {detail, bubbles: true, composed: true});
            this.dispatchEvent(event); 
        } catch(e) {
            console.log(e)
        }
    }
}
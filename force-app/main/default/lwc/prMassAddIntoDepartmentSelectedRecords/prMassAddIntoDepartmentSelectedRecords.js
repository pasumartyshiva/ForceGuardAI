import { LightningElement, api } from 'lwc';

export default class PrMassAddIntoDepartmentSelectedRecords extends LightningElement {
     // LWC data
     @api records;
     @api objectApi;
     recordsCount = 0;

     renderedCallback() {
         this.recordsCount = this.records.length;
     }
 
     // Finds the record to remove and dispatches the event
     deleteRecord(event) {
         const recordId = event.currentTarget.dataset.id;
         const record = this.records.find(record => record.Id == recordId);
         // Parent component takes care of the logic
         const deleteEvent = new CustomEvent('deleterecord', { detail: JSON.stringify(record) });
         this.dispatchEvent(deleteEvent);
     }
}
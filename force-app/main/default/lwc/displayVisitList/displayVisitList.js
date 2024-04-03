import { LightningElement, wire, track, api } from 'lwc';
import getVisitList from '@salesforce/apex/visitActivityList.getVisitList';

export default class DisplayVisitList extends LightningElement {
error;
    @track columns = [
        { 
            label: 'Name', 
            fieldName: 'visitUrl',
            type: 'url',
            typeAttributes: {
                label: { fieldName: 'visitName' },
                target: '_blank'
            },
                         initialWidth: 100
                 
        }, 
        { 
            label: '  Visit Date', 
            fieldName: 'visitDate', 
            type: 'date-local' ,
            typeAttributes: {
                day: "numeric",
                month: "numeric",
                year: "numeric"
            },
            initialWidth: 100
        },
        { 
            label: 'Partner Owner Name', 
            fieldName: 'partnerOwner',
            type: 'text',
            initialWidth: 150
        },
        { 
            label: 'Sales Channel', 
            fieldName: 'salesChannel',
            type: 'picklist',
            initialWidth: 150
        },       
        { 
            label: 'Activity', 
            fieldName: 'activity',
            type: 'text',
            initialWidth: 150
        },   
        { 
            label: 'Notes', 
            fieldName: 'notes',
            type: 'longtext',
            initialwidth: 200, 
            wrapText: true
        }

    ];  

    @track error;
    @track visits = [];
    @api recordId;

    @wire(getVisitList, { AccountId: '$recordId' })
    wiredOpps({error,data}) {
        if (data) {
            this.visits = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.visits = undefined;
        }
    }
 
}
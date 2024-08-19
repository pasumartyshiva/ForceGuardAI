import LightningDatatable from 'lightning/datatable';
import button from './button.html';

export default class cDataTable extends LightningDatatable {
    static customTypes = {
        button: {
            template: button,
            typeAttributes: ['buttonlabel', 'recordid', 'recorddata'],
        }
    };
}
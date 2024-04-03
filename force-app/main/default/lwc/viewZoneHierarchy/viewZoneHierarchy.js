import {LightningElement, wire, api} from "lwc";
import getHierarchy from "@salesforce/apex/ViewZoneHierarchyController.getZoneHierarchyById";

export default class ViewZoneHierarchy extends LightningElement {
    @api recordId;
    hierarchy;
    error;

    @wire(getHierarchy, {sObjectId: '$recordId'})
    wiredHierarchy({error, data}) {
        if (data) {
            this.hierarchy = data;
        } else {
            this.error = JSON.stringify(error);
        }
    }
}
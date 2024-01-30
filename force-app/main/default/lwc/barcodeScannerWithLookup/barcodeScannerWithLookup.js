import { LightningElement, track, wire, api } from "lwc";
import { getBarcodeScanner } from "lightning/mobileCapabilities";
import { graphql, gql } from "lightning/uiGraphQLApi";
import {createRecord} from "lightning/uiRecordApi";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import PRODUCTTRANSFER_OBJECT from '@salesforce/schema/ProductTransfer';
import PRODUCT_NAME from '@salesforce/schema/ProductTransfer.Product2Id';
import TRANSFER_QUANTITY from '@salesforce/schema/ProductTransfer.QuantitySent';
import TRANSFER_MEASURE from '@salesforce/schema/ProductTransfer.QuantityUnitOfMeasure';
import TRANSFER_PRODUCT_ITEM from '@salesforce/schema/ProductTransfer.SourceProductItemId';
import TRANSFER_PRODUCT_DESCRIPTION from '@salesforce/schema/ProductTransfer.Description';
import TRANSFER_DESTINATION_LOCATION from '@salesforce/schema/ProductTransfer.DestinationLocationId';
import Id from '@salesforce/user/Id';

const columns = [
  { label: "Product Name", fieldName: "Product_Name__c", type: "string"},
  { label: "Serial Number", fieldName: "SerialNumber", type: "string"},
];

export default class BarcodeScannerWithLookup extends LightningElement {
  @api recordId;
  scanner;
  @track scannedBarcode = null;
  @track errorMessage = null;
  @track multipleResultMessage = null;
  @track singleResultMessage = null;
  scanButtonDisabled = false;
  // Array to display
  serializedProducts=null;
  selectedRecord=null;
  // Columns for datatable
  columns = columns;
  userId=Id;
  serviceResource;
 
  @wire(graphql, {
    query: "$serializedProductQuery",
    variables: "$graphqlVariables",
    operationName: "serializedProductBarcodeLookup",
  })

  graphqlResult({ data, errors }) 
  {
    console.log("data", data);
    console.log("errors", errors);

   if (data) 
    {
      this.errorMessage = null;
      this.serviceResource=data.uiapi.query.ServiceResource.edges.map((edge) => ({
        Id: edge.node.Id,
        Location_Id: edge.node.LocationId.value,
       
      }));

      this.serializedProducts = data.uiapi.query.SerializedProduct.edges.map((edge) => ({
        Id: edge.node.Id,
        Product_Name__c: edge.node.Product_Name__c.value,
        SerialNumber: edge.node.SerialNumber.value,
        Product2Id: edge.node.Product2Id.value,
        ProductItemId: edge.node.ProductItemId.value,
      }));
   } 
    
    if (this.serializedProducts.length > 1 && this.scannedBarcode){
      this.errorMessage = null;
      this.singleResultMessage = null;
      this.multipleResultMessage = `More than one Product was found for the scanned Barcode. Please select one and continue:`;
    }
   
   else if (!this.serializedProducts.length > 0 && this.scannedBarcode) 
    {
      this.serializedProducts =null;
      this.row=null;
      this.multipleResultMessage = null;
      this.singleResultMessage = null;
      this.errorMessage = `Could not find any available Serialized Product with Serial Number ${this.scannedBarcode}`;
    } 
    else {
      this.selectedRecord=this.serializedProducts;
      this.errorMessage = null;
      this.multipleResultMessage = null;
      this.singleResultMessage = `Serialized Product found!`;
    }
    
  }

  connectedCallback() {
    this.scanner = getBarcodeScanner();
    if (!this.scanner?.isAvailable()) {
      this.scanButtonDisabled = true;
    }
  }

  get serializedProductQuery() {
    if (!this.scannedBarcode) return undefined;

    return gql`
      query serializedProductBarcodeLookup($upc: String, $srId : ID) {
        uiapi {
          query {
            SerializedProduct(
                where:{
                    and:[
                    { SerialNumber: {eq: $upc} }
                    { Status: {eq: "Available"} }
                    ]}
                ){
              edges {
                node {
                  Id 
                  Product_Name__c {
                    value
                  }
                  SerialNumber {
                    value
                  }
                  Product2Id {
                    value
                  }
                  ProductItemId {
                    value
                  }
                }
              }
            }
            ServiceResource 
            (
              where:{
                and:[
                  { RelatedRecordId: {eq: $srId} }
                  { IsActive:{ eq : true} }
                  ]}
              )
              {
              edges {
                node {
                  Id
                LocationId {
                  value
                }
                  
                }
              }
            }
          }
        }
      }
    `;
  }

  get graphqlVariables() {
    return {
      upc: this.scannedBarcode,
      srId: this.userId
      
    };
  }

  handleBeginScanClick(event) {
    this.scannedBarcode = null;
    this.serializedProducts = null;
    this.errorMessage = null;
    this.multipleResultMessage = null;
    this.singleResultMessage = null;

    if (this.scanner?.isAvailable()) {
      const scanningOptions = {
        //barcodeTypes: [this.scanner.barcodeTypes.EAN_13],
        barcodeTypes:["code128","code39", "code93", "ean13", "ean8", "upca", "upce", "qr", "datamatrix", "itf", "pdf417"],
        instructionText: "Position barcode in the scanner view.\nPress x to stop.",
        successText: "Successful Scan!",
      };
      this.scanner
        .beginCapture(scanningOptions)
        .then((result) => {
          console.log(result);

          this.scannedBarcode = result.value;
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Successful Scan",
              message: "Barcode scanned successfully",
              variant: "success",
            }),
          );
        })
        .catch((error) => {
          console.error(error);

          if (error.code === "USER_DISMISSED") {
            this.dispatchEvent(
              new ShowToastEvent({
                title: "Scanning Cancelled",
                message: "Scanning Cancelled",
                mode: "sticky",
              }),
            );
          } else {
            this.dispatchEvent(
              new ShowToastEvent({
                title: "Barcode Scanner Error",
                message: error.message,
                variant: "error",
                mode: "sticky",
              }),
            );
          }
        })
        .finally(() => {
          console.log("Scan Complete");

          this.scanner.endCapture();
        });
    } else {
      console.log(event);

      this.dispatchEvent(
        new ShowToastEvent({
          title: "Barcode Scanner is Not Available",
          message: "Failed to open Barcode Scanner",
          variant: "error",
        }),
      );
    }
  }

  handleBeginProductTransfer(){
    //this.row=JSON.stringify(this.serviceResource);
    const fields = {};
    fields[PRODUCT_NAME.fieldApiName]=this.selectedRecord.map((item=>item.Product2Id)).toString();
    fields[TRANSFER_QUANTITY.fieldApiName]=1;
    fields[TRANSFER_MEASURE.fieldApiName]="Each";
    fields[TRANSFER_PRODUCT_ITEM.fieldApiName]=this.selectedRecord.map((item=>item.ProductItemId)).toString();
    fields[TRANSFER_PRODUCT_DESCRIPTION.fieldApiName]=this.selectedRecord.map((item=>item.SerialNumber)).toString();
    fields[TRANSFER_DESTINATION_LOCATION.fieldApiName]=this.serviceResource.map((rec=>rec.Location_Id)).toString();
    const recordInput = { apiName: PRODUCTTRANSFER_OBJECT.objectApiName , fields};
    
    createRecord(recordInput)
    .then(pt => {
       //this.ptID= pt.id;
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Serialized Product has been moved to your inventory',
                variant: 'success',
            }),
        );
    })
    .catch(error => {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Error moving Serialized Product',
                message: error.body.message,
                variant: 'error',
            }),
        );
    }); 
    
    //this.row=this.row+this.ptID;
    
    //this.row=this.row+fields[PRODUCTTRANSFERTRANSACTION_PTID.fieldApiName]+"  Value:"+fields[PRODUCTTRANSFERTRANSACTION_SPID.fieldApiName];

    return;

  }
  handleRowSelection = event => {
    var selectedRows = event.detail.selectedRows;
    console.log('selectedRow=='+JSON.stringify(selectedRows));
    if (selectedRows.length > 1) {
        var el = this.template.querySelector('lightning-datatable');
        selectedRows = el.selectedRows = el.selectedRows.slice(1);
        this.selectedRecord= el.getSelectedRows();
        event.preventDefault();
        
    }
    else
    {
      var el = this.template.querySelector('lightning-datatable');
      this.selectedRecord=el.getSelectedRows();
    }
    return;
}
}
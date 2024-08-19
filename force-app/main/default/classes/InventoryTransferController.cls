/**
* @class          InventoryTransferController
* @description    Class to handle Inventory Transfers and RMA
*/


public without sharing class InventoryTransferController {
    
    @AuraEnabled(cacheable=true)
    public static List<InventoryWrapper> getInventoryRecords(String objectName, String recordId) {
        List<InventoryWrapper> wrapperList = new List<InventoryWrapper>();
        
        if(objectName == 'Patient'){
            Map<String,List<InventoryWrapper>> wrapperMap = new Map<String,List<InventoryWrapper>>();
            for(Asset asset: [Select Id, Name, AccountId, Address, Product2Id, Product2.Name, Product2.Family, IsSerialized__c, Product2.ProductCode, Product2.IsSerialized, Case__r.End_of_Use_Date__c, Product2.Product_Category__c,  
                              Case__c, Quantity, SerialNumber, UsageEndDate,SalesOrder__c, (Select Id, ReturnOrderLineItemNumber, CCR__c, CCR__r.CCR_Number__c, RMA__c, RMA_Type__c, ProductItem.QuantityOnHand, QuantityReturned,  
                                                                                            ReasonForReturn from ReturnOrderLineItems order by createdDate desc LIMIT 1) from Asset where AccountId = :recordId AND Product2Id != NULL AND Status!='Closed RMA']){
                                                                                                if(asset.ReturnOrderLineItems != null && asset.ReturnOrderLineItems.size() > 0){
                                                                                                    wrapperList.add(new InventoryWrapper(asset, asset.ReturnOrderLineItems[0],null));
                                                                                                }else{
                                                                                                    wrapperList.add(new InventoryWrapper(asset, null,null));
                                                                                                }            
                                                                                            }
            
        }else if(objectName == 'Location'){
            
            for(SerializedProduct sp: [Select Id, ProductItemId, Product2.Name, Product2.Family, SerialNumber, Product2Id, Product2.ProductCode, Product2.IsSerialized, Product2.Product_Category__c, 
                                       (Select Id, ReturnOrderLineItemNumber, CCR__c, CCR__r.CCR_Number__c, RMA__c, RMA_Type__c, ProductItem.QuantityOnHand, QuantityReturned, 
                                        ReasonForReturn from Return_Order_Line_Items__r order by createdDate desc LIMIT 1),(Select id,SalesOrder__c  from Shipments__r order by createdDate desc LIMIT 1)  
                                       from SerializedProduct where ProductItem.IsProduct2Serialized = true AND ProductItem.LocationId = :recordId AND Status != 'Consumed']){
                                           
                                           if(sp.Return_Order_Line_Items__r != null && sp.Return_Order_Line_Items__r.size() > 0){
                                               if(sp.Shipments__r!=null && sp.Shipments__r.size()>0 && sp.Shipments__r[0].SalesOrder__c!=null){
                                                   wrapperList.add(new InventoryWrapper(sp, sp.Return_Order_Line_Items__r[0],sp.Shipments__r[0].SalesOrder__c));
                                               }
                                               else{
                                                   wrapperList.add(new InventoryWrapper(sp, sp.Return_Order_Line_Items__r[0],null));
                                               }
                                           }else{
                                               if(sp.Shipments__r!=null && sp.Shipments__r.size()>0 && sp.Shipments__r[0].SalesOrder__c!=null){
                                                   wrapperList.add(new InventoryWrapper(sp, null,sp.Shipments__r[0].SalesOrder__c));
                                               }
                                               else{
                                                   wrapperList.add(new InventoryWrapper(sp, null,null));
                                               }
                                           }
                                       }
            
            for(ProductItem pi: [Select Id, SerialNumber, Product2Id, Product2.Name, QuantityOnHand, Product2.Family, Product2.ProductCode, Product2.IsSerialized, Product2.Product_Category__c,  
                                 (Select Id, ReturnOrderLineItemNumber, CCR__c, CCR__r.CCR_Number__c, RMA__c, RMA_Type__c, ProductItem.QuantityOnHand, QuantityReturned,  
                                  ReasonForReturn from ReturnOrderLineItems order by createdDate desc LIMIT 1),(Select id,SalesOrder__c  from Shipments__r order by createdDate desc LIMIT 1) from ProductItem where IsProduct2Serialized = false AND LocationId = :recordId]){
                                      
                                      if(pi.ReturnOrderLineItems != null && pi.ReturnOrderLineItems.size() > 0){
                                          if(pi.Shipments__r !=null && pi.Shipments__r.size()>0 && pi.Shipments__r[0].SalesOrder__c!=null){
                                              wrapperList.add(new InventoryWrapper(pi, pi.ReturnOrderLineItems[0],pi.Shipments__r[0].SalesOrder__c));
                                          }
                                          else{
                                              wrapperList.add(new InventoryWrapper(pi, pi.ReturnOrderLineItems[0],null));
                                          }
                                          
                                          
                                      }else{
                                          if(pi.Shipments__r !=null && pi.Shipments__r.size()>0 && pi.Shipments__r[0].SalesOrder__c!=null){
                                              wrapperList.add(new InventoryWrapper(pi, null,pi.Shipments__r[0].SalesOrder__c));
                                          }
                                          else{
                                              wrapperList.add(new InventoryWrapper(pi, null,null));
                                          }
                                      }
                                  }
        }
        System.debug('productlist'+wrapperList);
        return wrapperList;         
    }
    
    @AuraEnabled
    public static String createRmaRecords(String objectName, String recordId, String ccrId, List<Map<String, String>> selectedRecJson,Map<String, Object> returnOrderParams) {
        List<ReturnOrderLineItem> roliList = new List<ReturnOrderLineItem>();
        ReturnOrder returnOrderToInsert = new ReturnOrder(CCR__c = ccrId != null ? ccrId : null, 
                                                          Send_to_Epicor__c = false, 
                                                          SourceLocationId = objectName == 'Location' ?  recordId : null,
                                                          AccountId = objectName == 'Patient' ?  recordId : null,
                                                          Return_Order_Category__c = String.isNotBlank((String) returnOrderParams.get('category'))?(String) returnOrderParams.get('category'): '',
                                                          HazMat__c = (Boolean) returnOrderParams.get('hazmat'),
                                                          DLOnReceipt__c  = (Boolean) returnOrderParams.get('dlOnReceipt'),
                                                          ISP__c  = (Boolean) returnOrderParams.get('isp'),
                                                          Holter__c  = (Boolean) returnOrderParams.get('holter'),
                                                          IBCleaning__c  = (Boolean) returnOrderParams.get('ibCleaning'),
                                                          P1S1__c  = (Boolean) returnOrderParams.get('p1s1'),
                                                          Is_the_Patient_Ending_Use__c   = (Boolean) returnOrderParams.get('isPatientEndingUse'),
                                                          Notes__c  = String.isNotBlank((String) returnOrderParams.get('notes'))?(String) returnOrderParams.get('notes'): '');
        
        insert returnOrderToInsert;
        
        for (Map<String, String> fields : selectedRecJson) {
            roliList.add(new ReturnOrderLineItem(ReturnOrderId = returnOrderToInsert.Id, RMA_Type__c = fields.get('rmaType'), ReasonForReturn = fields.get('rmaReason'), 
                                                 CCR__c = ccrId != null ? ccrId : null, Product2Id = fields.get('product2Id'), 
                                                 AssetId = objectName == 'Patient' ?  fields.get('Id') : null, 
                                                 ProductItemId = ((objectName == 'Location')||(objectName == 'SalesOrder')) && fields.get('serialNumber') == null ?  fields.get('Id') : null, 
                                                 Serialized_Inventory__c = ((objectName == 'Location')||(objectName == 'SalesOrder')) && fields.get('serialNumber') != null ?  fields.get('Id') : null, 
                                                 QuantityReturned = fields.get('quantity') != null ? integer.valueof(fields.get('quantity')) : 1,
                                                 Status__c  = 'Open'));
        }
        insert roliList;
        returnOrderToInsert.Send_to_Epicor__c = true;
        update returnOrderToInsert;
        return returnOrderToInsert.Id;    
    }
    
    @AuraEnabled
    public static String transferProducts(String objectName, String recordId, String toObjectName, String toRecordId, List<Map<String, String>> selectedRecJson, String deletAssets){
        List<Asset> assetList = new List<Asset>();
        List<ProductTransfer> prodTransList = new List<ProductTransfer>();
        List<ProductTransferState> prodTransStateList = new List<ProductTransferState>();
        List<SerializedProduct> spList = new List<SerializedProduct>();
        List<ProductItem> piList = new List<ProductItem>();
        Set<Id> assetIdSet = new Set<Id>();
        Set<Id> prodIdSet = new Set<Id>();
        Set<Id> remProdIdSet = new Set<Id>();
        Map<Id, ProductItem> piLocMap = new Map<Id, ProductItem>();
        Map<Id, Integer> prodQtyMap = new Map<Id, Integer>();
        Map<Id, Id> prodAssetIdMap = new Map<Id, Id>();
        List<ProductItem> newPiList = new List<ProductItem>();
        Integer qty;
        Integer extQty;
        
        Map<Id, Id> prodSerializedProdIdMap = new Map<Id, Id>();
        for (Map<String, String> fields : selectedRecJson) {
            if(fields.get('serializedProductId') != null){
                prodSerializedProdIdMap.put(fields.get('product2Id'), fields.get('serializedProductId'));
            }
            prodTransList.add(new ProductTransfer(From_Patient__c = objectName == 'Patient' ? recordId : null, 
                                                  To_Patient__c = toObjectName == 'Patient' ? toRecordId: null, 
                                                  SourceLocationId = objectName == 'Location' ? recordId : null,
                                                  DestinationLocationId = toObjectName == 'Location' ? toRecordId : null,
                                                  Product2Id = fields.get('product2Id'), 
                                                  SourceProductItemId = fields.get('productItemId'),
                                                  QuantitySent = fields.get('quantity') != null ? integer.valueof(fields.get('quantity')) : 1));
        }
        insert prodTransList;
        
        List<ProductTransfer> receiveProductTranferList = new List<ProductTransfer>();
        List<ProductTransfer> sentProductTranferList = new List<ProductTransfer>();
        List<ProductTransferState> sentPstList = new List<ProductTransferState>();
        List<ProductTransferState> receivePstList = new List<ProductTransferState>();
        
        for(ProductTransfer pt: [Select Id, SourceLocationId, SourceProductItemId, DestinationLocationId, Product2Id, IsSent, Product2.IsSerialized, QuantityReceived, IsReceived, QuantitySent from ProductTransfer where Id IN :prodTransList AND Product2.IsSerialized = true AND SourceProductItemId != null]){
            sentPstList.add(new ProductTransferState(ProductTransferId = pt.Id, SerializedProductId = prodSerializedProdIdMap.get(pt.Product2Id), Action = 'Send', TransferState = 'Available'));
            pt.IsSent = true;
            sentProductTranferList.add(pt);
            receivePstList.add(new ProductTransferState(ProductTransferId = pt.Id, SerializedProductId = prodSerializedProdIdMap.get(pt.Product2Id),Action = 'Receive', TransferState = 'Available'));
        }
        
        if(sentPstList != null && sentPstList.size() > 0){
            insert sentPstList;
            update sentProductTranferList;
            insert receivePstList;
        }
        
        for(ProductTransfer pt: [Select Id, SourceLocationId, DestinationLocationId, Product2.IsSerialized, QuantityReceived, IsReceived, QuantitySent from ProductTransfer where Id IN :prodTransList AND Product2.IsSerialized = false]){
            pt.QuantityReceived = pt.QuantitySent;
            pt.IsReceived = true;
            receiveProductTranferList.add(pt);
        }
        if(receiveProductTranferList != null && receiveProductTranferList.size() > 0){
            update receiveProductTranferList;
        }
        
        if(objectName == 'Patient' && toObjectName == 'Patient'){
            for (Map<String, String> fields : selectedRecJson) {
                assetList.add(new Asset(Id = fields.get('Id'), AccountId = toRecordId));
            }
            update assetList;
            
        }else if(objectName == 'Patient' && toObjectName == 'Location'){
            
            for (Map<String, String> fields : selectedRecJson) { 
                assetIdSet.add(fields.get('Id'));
                if(boolean.valueof(fields.get('IsSerialized'))){
                    prodIdSet.add(fields.get('product2Id'));    
                    remProdIdSet.add(fields.get('product2Id')); 
                }
            }
            
            for(ProductItem pi: [select Id, Product2Id, LocationId, QuantityOnHand from ProductItem where Product2Id = :prodIdSet AND LocationId = :toRecordId]){
                piLocMap.put(pi.Product2Id, pi);
                remProdIdSet.remove(pi.Product2Id);
            }
            
            if(remProdIdSet != null && remProdIdSet.size() > 0){
                for(Id prodId: remProdIdSet){
                    newPiList.add(new ProductItem(Product2Id = prodId, LocationId = toRecordId, QuantityOnHand = 0));
                }
                insert newPiList;
                for(ProductItem pi: newPiList){
                    piLocMap.put(pi.Product2Id, pi);
                }
            }
            
            for(SerializedProduct sp: [Select Id, AssetId, Product2Id, ProductItemId from SerializedProduct where AssetId IN :assetIdSet]){
                sp.AssetId = null;
                if(piLocMap != null && piLocMap.containsKey(sp.Product2Id)){
                    sp.ProductItemId = piLocMap.get(sp.Product2Id).Id;
                }
                spList.add(sp);
            } 
            if(spList != null && spList.size() > 0){
                update spList;
            }
            
            if(deletAssets == 'Yes'){
                System.debug('----Im Here delete----');
                delete [select Id from Asset where Id IN :assetIdSet];
            }else{
                for(Asset ast: [Select Id, Status from Asset where Id IN :assetIdSet]){
                    ast.Status = null;
                    assetList.add(ast);
                }
                update assetList;
            }
            
        }else if(objectName == 'Location' && toObjectName == 'Patient'){
            List<SerializedProduct> updatedSpList = new List<SerializedProduct>();
            for (Map<String, String> fields : selectedRecJson) {
                if(fields.get('serialNumber') != null){
                    spList.add(new SerializedProduct(Id = fields.get('Id'), ProductItemId = null, Status = 'Available', Product2Id = fields.get('product2Id')));
                    assetList.add(new Asset(AccountId = toRecordId, Product2Id = fields.get('product2Id'), Quantity = fields.get('quantity') != null ? integer.valueof(fields.get('quantity')) : 1,
                                            Name = fields.get('productName'), SerialNumber = fields.get('serialNumber'), LocationId = recordId));
                }else{
                    assetList.add(new Asset(AccountId = toRecordId, Product2Id = fields.get('product2Id'), Quantity = fields.get('quantity') != null ? integer.valueof(fields.get('quantity')) : 1,
                                            LocationId = recordId, Name = fields.get('productName')));
                }
            }
            insert assetList;
            
            for(Asset ast: assetList){
                prodAssetIdMap.put(ast.Product2Id, ast.Id);
            }
            
            for(SerializedProduct sp: spList){
                sp.AssetId = prodAssetIdMap.get(sp.Product2Id);
                updatedSpList.add(sp);
            }
            if(updatedSpList != null && updatedSpList.size() > 0){
                update updatedSpList;
                spList = new List<SerializedProduct>();
            }
            
            for(SerializedProduct sp: updatedSpList){
                sp.Status = 'Consumed';
                spList.add(sp);
            }
            if(spList != null && spList.size() > 0){
                update spList;
            } 
            
        }
        
        return null;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<InventoryWrapper> getInventoryRecordsBySalesOrder(String salesOrderNumber){
        List<InventoryWrapper> wrapperList = new List<InventoryWrapper>();
        for(SerializedProduct sp: [Select Id, ProductItemId, Product2.Name, Product2.Family, SerialNumber, Product2Id, Product2.ProductCode, Product2.IsSerialized, Product2.Product_Category__c, 
                                   (Select Id, ReturnOrderLineItemNumber, CCR__c, CCR__r.CCR_Number__c, RMA__c, RMA_Type__c, ProductItem.QuantityOnHand, QuantityReturned 
                                    From Return_Order_Line_Items__r order by createdDate desc LIMIT 1) 
                                   From SerializedProduct Where AssetId =Null 
                                   And Id In (Select Serialized_Product__c  from Shipment Where SalesOrder__c =:salesOrderNumber)]){
                                       
                                       if(sp.Return_Order_Line_Items__r != null && sp.Return_Order_Line_Items__r.size() > 0){
                                           wrapperList.add(new InventoryWrapper(sp, sp.Return_Order_Line_Items__r[0],null));
                                       }else{
                                           wrapperList.add(new InventoryWrapper(sp, null,null));
                                       }                     
                                   }
        return wrapperList;
    }
    
    public class InventoryWrapper{
        @AuraEnabled
        public SObject invRecord;
        
        @AuraEnabled
        public ReturnOrderLineItem rma;
        
        @AuraEnabled
        public String salesOrderNumber;
        
        public InventoryWrapper(SObject invRecord, ReturnOrderLineItem rma,String salesOrderNumber){
            this.invRecord = invRecord;
            this.rma = rma;
            this.salesOrderNumber = salesOrderNumber;
        }
    }
}
@isTest
public class InventoryTransferControllerTest {
    
    @testSetup static void setup() {
        Account acc = new Account();
        acc.Name = 'Test Patient';
        insert acc;
        Schema.Location loc = new Schema.Location();
        loc.Name = 'Test Location';
        loc.IsInventoryLocation = true;
        insert loc;
        Product2 prod = new Product2();
        prod.Name = 'Test Product1';
        prod.IsSerialized = true;
        insert prod;
        Product2 prod2 = new Product2();
        prod2.Name = 'Test Product2';
        prod2.IsSerialized = false;
        insert prod2;
        Product2 prod3 = new Product2();
        prod3.Name = 'Test Product3';
        prod3.IsSerialized = false;
        insert prod3;
        Asset asset = new Asset();
        asset.Name = 'Test Asset1';
        asset.AccountId = acc.Id;
        asset.Product2Id = prod.Id;
        insert asset;
        Asset asset2 = new Asset();
        asset2.Name = 'Test Asset2';
        asset2.AccountId = acc.Id;
        asset2.Product2Id = prod.Id;
        insert asset2;
        ProductItem item = new ProductItem();
        item.Product2Id = prod.Id;
        item.LocationId = loc.Id;
        item.QuantityOnHand = 0;
        insert item;
        ProductItem item2 = new ProductItem();
        item2.Product2Id = prod2.Id;
        item2.LocationId = loc.Id;
        item2.QuantityOnHand = 1;
        insert item2;
        ProductItem item3 = new ProductItem();
        item3.Product2Id = prod3.Id;
        item3.LocationId = loc.Id;
        item3.QuantityOnHand = 1;
        insert item3;
        SerializedProduct sp = new SerializedProduct();
        sp.Product2Id = prod.Id;
        sp.ProductItemId = item.Id;
        sp.SerialNumber = '12345';
        sp.Status = 'Available';
        insert sp;
        SerializedProduct sp2 = new SerializedProduct();
        sp2.Product2Id = prod.Id;
        sp2.ProductItemId = item.Id;
        sp2.SerialNumber = '123456';
        sp2.Status = 'Available';
        insert sp2;
        ReturnOrder ro1 = new ReturnOrder();
        ro1.Status = 'New';
        insert ro1;
        ReturnOrderLineItem  rma1 = new ReturnOrderLineItem();
        rma1.ReturnOrderId = ro1.Id;
        rma1.Status__c = 'Open';
        rma1.QuantityReturned = 1;
        rma1.AssetId = asset.Id;
        rma1.Product2Id = prod.Id;
        insert rma1;
        ReturnOrderLineItem  rma2 = new ReturnOrderLineItem();
        rma2.ReturnOrderId = ro1.Id;
        rma2.Status__c = 'Open';
        rma2.QuantityReturned = 1;
        rma2.Serialized_Inventory__c = sp.Id;
        rma2.Product2Id = prod.Id;
        insert rma2;
        ReturnOrderLineItem  rma3 = new ReturnOrderLineItem();
        rma3.ReturnOrderId = ro1.Id;
        rma3.Status__c = 'Open';
        rma3.QuantityReturned = 1;
        rma3.ProductItemId = item2.Id;
        rma3.Product2Id = prod2.Id;
        insert rma3;
        Shipment ship1 = new Shipment();
        ship1.Serialized_Product__c = sp.Id;
        ship1.SalesOrder__c = '12345';
        ship1.ShipToName ='Test';
        insert ship1;
        Shipment ship2 = new Shipment();
        ship2.Product_Item__c = item2.Id;
        ship2.SalesOrder__c = '123456';
        ship2.ShipToName ='Test2';
        insert ship2;
        
    }
    
    @isTest
    public static void testGetInventoryRecords(){
        Id patientId = [Select Id from Account limit 1]?.Id;
        Id locationId = [Select Id from Location limit 1]?.Id;
        Test.startTest();
        InventoryTransferController.getInventoryRecords('Patient',patientId);
        InventoryTransferController.getInventoryRecords('Location',locationId);
        Test.stopTest();
    }
    
    @isTest
    public static void testGetInventoryRecordsBySalesOrder(){
        Test.startTest();
        InventoryTransferController.getInventoryRecordsBySalesOrder('12345');
        Test.stopTest();
    }
    
    @isTest
    public static void testCreateRmaRecords(){
        String objectName = 'Patient';
        String ccrId = null;
        Id patientId = [Select Id from Account limit 1]?.Id;
        Id assetId  =[Select Id from Asset where name='Test Asset1']?.Id;
        Id productId = [Select Id from Product2 where name='Test Product1']?.Id;
        List<Map<String, String>> selectedRecJson = new List<Map<String, String>>();
        Map<String, Object> returnOrderParams = new Map<String, Object>{
            'category' => 'CCR - Loaner Equipment',
                'hazmat' => false,
                'dlOnReceipt' => true,
                'isp' => false,
                'holter' => true,
                'ibCleaning' => false,
                'p1s1' => true,
                'isPatientEndingUse' => false,
                'notes' => 'Test notes'
                };
                    
                    // Add a selected record JSON
                    Map<String, String> selectedRecord = new Map<String, String>{
                        'rmaType' => '75 - International Complaint',
                            'rmaReason' => 'Defective',
                            'product2Id' => productId,
                            'Id' => assetId,
                            'quantity' => '1'
                            };
                                selectedRecJson.add(selectedRecord);
        Test.startTest();
        InventoryTransferController.createRmaRecords(objectName, patientId, ccrId, selectedRecJson, returnOrderParams);
        Test.stopTest();
    }
    
    @isTest
    public static void testTransferProducts(){
        String objectName = 'Patient';
        String toObjectName = 'Location';
        String objectName2 = 'Location';
        String toObjectName2 = 'Patient';
        Id patientId = [Select Id from Account limit 1]?.Id;
        Id locationId = [Select Id from Location limit 1]?.Id;
        Id productId = [Select Id from Product2 where name='Test Product1']?.Id;
        Id itemId = [Select Id from ProductItem where Product2Id=:productId limit 1]?.Id;
        Id spId   = [Select Id from SerializedProduct where ProductItemId =:itemId limit 1]?.Id;
        Id assetId  =[Select Id from Asset where name='Test Asset1']?.Id;
        List<Map<String, String>> selectedRecJson = new List<Map<String, String>>();
        List<Map<String, String>> selectedRecJson2 = new List<Map<String, String>>();
        String deleteAssets = 'Yes';
        
        // Add a selected record JSON
        Map<String, String> selectedRecord = new Map<String, String>{
            'product2Id' => productId,
                'IsSerialized'       => 'true',
                'Id' =>  assetId,   
                'quantity' => '1'
                };
                    Map<String, String> selectedRecord2 = new Map<String, String>{
                        'product2Id' => productId,
                            'IsSerialized'       => 'true',
                            'productItemId' =>  itemId,
                            'serializedProductId'=> spId,
                            'Id' =>assetId,    
                            'quantity' => '1',
                            'productName' => 'Test Product'
                            };
                                selectedRecJson.add(selectedRecord);
        selectedRecJson2.add(selectedRecord2);
        Test.startTest();
        InventoryTransferController.transferProducts(objectName, patientId, toObjectName, locationId, selectedRecJson, deleteAssets);
        InventoryTransferController.transferProducts(objectName2,locationId , toObjectName2, patientId, selectedRecJson2, deleteAssets);
        Test.stopTest();
    }
}
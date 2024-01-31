/**
 * @class          SalesOrderProductsTest
 * @description    Test Class for SalesOrderProducts
 */
 
@IsTest
private class SalesOrderProductsTest {
    @TestSetup
    private static void setupTestData() {
        Id patientRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Patient').getRecordTypeId();
        Id pricebookId = Test.getStandardPricebookId();
        
        Account acc = new Account(FirstName = 'John', LastName = 'Smith', RecordTypeId = patientRecordTypeId);
        insert acc;
        
        ContactPointAddress cpa = new ContactPointAddress(Name = 'Default Address', ParentId = acc.Id, IsDefault = true, PostalCode = '94111', City = 'San Francisco');
        insert cpa;
        
        CT_Territory_Hierarchy__c territory = new CT_Territory_Hierarchy__c(Name = 'Pikeville KY', CT_Region_Code__c = 1);
        insert territory;
        
        Zip_Code_Territory__c zct = new Zip_Code_Territory__c(Zip_Code__c = '94111', CT_Territory__c = territory.Id);
        insert zct;
        
        Product2 prod1 = new Product2(Name = 'Test Product1', Description = 'Test Product Entry 1', ProductCode = 'P001', isActive = true, AC__c = true, Family = 'LifeVest');
        insert prod1;
        
        Product2 prod2 = new Product2(Name = 'Test Product2', Description = 'Test Product Entry 2', ProductCode = 'P002', isActive = true, Region_Code__c = '1,2', AAC__c = true, Family = 'LifeVest');
        insert prod2;
        
        Product2 fullSystem = new Product2(Name = 'Full System', Description = 'Full System', ProductCode = 'FS', isActive = true, Region_Code__c = '1', Family = 'LifeVest');
        insert fullSystem;
        
        PricebookEntry standardPrice1 = new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = prod1.Id, UnitPrice = 1, IsActive = true, UseStandardPrice = false);
        insert standardPrice1;
        
        PricebookEntry standardPrice2 = new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = prod2.Id, UnitPrice = 1, IsActive = true, UseStandardPrice = false);
        insert standardPrice2;
        
        PricebookEntry standardPrice3 = new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = fullSystem.Id, UnitPrice = 1, IsActive = true, UseStandardPrice = false);
        insert standardPrice3;
        
        Order salesOrder = new Order(Name = 'Test Order', Status = 'Draft', EffectiveDate = system.today(), AccountId = acc.id, Pricebook2Id =  pricebookId, 
                        Who_is_the_Inventory_for__c = 'Patient', Patient_Inventory_Is_For__c = acc.Id, Where_should_it_be_sent__c = 'self', Type = 'LifeVest');
        insert salesOrder;
    }
    
    @IsTest
    static void orderProductTest() {
        String salesOrderId = [Select Id from Order LIMIT 1].Id;
        List<String> salesOrderIdList = new List<String>();
        salesOrderIdList.add(salesOrderId);
        Test.startTest();
            List<SalesOrderProducts.ProductsWrapper> pwList = new List<SalesOrderProducts.ProductsWrapper>();
            pwList = SalesOrderProducts.execute(salesOrderIdList);
            Assert.areEqual(3, pwList[0].availableProductList.size(),'All 3 Products are fetched');
        Test.stopTest();      
    }
    
    @IsTest
    static void fullSystemTest() {
        String salesOrderId = [Select Id from Order LIMIT 1].Id;
        String fsProdId = [Select Id from PRoduct2 where Name = 'Full System'].Id;
        String fsPBEId = [Select Id from PricebookEntry where Product2.Id = :fsProdId].Id;
        OrderItem oi = new OrderItem(Quantity = 1, UnitPrice = 1, OrderId = salesOrderId, Product2Id = fsProdId, PricebookEntryId = fsPBEId);
        insert oi;
        List<String> salesOrderIdList = new List<String>();
        salesOrderIdList.add(salesOrderId);
        Test.startTest();
            List<SalesOrderProducts.ProductsWrapper> pwList = new List<SalesOrderProducts.ProductsWrapper>();
            pwList = SalesOrderProducts.execute(salesOrderIdList);
            Assert.isTrue(pwList[0].message != null, 'Message should not be empty');
        Test.stopTest();       
    }
}
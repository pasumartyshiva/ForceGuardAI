/**
 * @class          SalesOrderProducts
 * @description    Class to get Products for Sales Order
 */

public without sharing class SalesOrderProducts {
    @InvocableMethod
    public static List<ProductsWrapper> execute (List<String> salesOrderIdList) {
        Set<Id> existingSalesOrderProductsIdSet = new Set<Id>();
        Boolean orderHasFullSystemProduct = false;
        String regionCode;
        Product2 ProductRec;
        ProductsWrapper resultWrapper = new ProductsWrapper();
        List<ProductsWrapper> resultWrapperList = new List<ProductsWrapper>();
        List<Product2> ProductList = new List<Product2>();
        List<PricebookEntry> pbeList = new List<PricebookEntry>();
        Boolean includeProduct = false;
        
        Order salesOrderRec = [Select Id, Pricebook2Id, Type, ShippingPostalCode, (Select Id, Product2.Name, Product2Id from OrderItems) from Order where Id IN :salesOrderIdList LIMIT 1];
        String orderType = salesOrderRec.Type;
        String userDepartment = [Select Id, Department__c from User where Id = :UserInfo.getUserId() LIMIT 1].Department__c;

        for(OrderItem oi : salesOrderRec.OrderItems){
            existingSalesOrderProductsIdSet.add(oi.Product2Id);
            if(oi.Product2.Name == 'Full System'){
                orderHasFullSystemProduct = true;
            }
        }
        
        if(salesOrderRec.ShippingPostalCode != null){
            List<Zip_Code_Territory__c> zctList = new List<Zip_Code_Territory__c>();
            zctList = [Select Id, CT_Territory__c, CT_Territory__r.CT_Region_Code__c from Zip_Code_Territory__c where Zip_Code__c = :salesOrderRec.ShippingPostalCode LIMIT 1];
            if(zctList != null && !zctList.isEmpty() && zctList[0].CT_Territory__c != null && zctList[0].CT_Territory__r.CT_Region_Code__c !=null){
                regionCode = String.valueOf(zctList[0].CT_Territory__r.CT_Region_Code__c);
            }
        }
        
        String pbeQuery = 'Select Id, Pricebook2Id, Product2Id, Product2.Region_Code__c, Product2.Name, Product2.ProductCode, Product2.Description, Product2.Family, Product2.AC__c, Product2.AAC__c, Product2.AR__c, Product2.TS__c from PricebookEntry where Product2.IsActive = TRUE AND Product2Id NOT IN :existingSalesOrderProductsIdSet AND Product2.Family = :orderType AND Pricebook2Id = ';
        if(salesOrderRec.Pricebook2Id != null){
            String salesOrderPB = salesOrderRec.Pricebook2Id;
            pbeQuery = pbeQuery + ':salesOrderPB order by Product2.Name';
        }else{
            Id standardPriceBookId = [select Id from Pricebook2 where Name = 'Standard Price Book' LIMIT 1].Id;
            pbeQuery = pbeQuery + ':standardPriceBookId order by Product2.Name';
        }
        for(PricebookEntry pbe : Database.query(pbeQuery)){
            if((pbe.Product2.Name != 'Full system' || (pbe.Product2.Name == 'Full System' && existingSalesOrderProductsIdSet.isEmpty())) && 
                ((!pbe.Product2.AAC__c && !pbe.Product2.AC__c && !pbe.Product2.AR__c && !pbe.Product2.TS__c) || (pbe.Product2.AR__c && userDepartment == 'SS-Asset Recovery') || 
                (pbe.Product2.TS__c && userDepartment == 'SS-Technical Support') || (pbe.Product2.AC__c && userDepartment == 'SS-Account Coordinator')|| (pbe.Product2.AAC__c && userDepartment == 'SS-AAC'))){
                includeProduct = false;
                if(!String.isBlank(pbe.Product2.Region_Code__c) && !String.isBlank(regionCode)){
                    for(String productRC: pbe.Product2.Region_Code__c.split(',')){
                        if(productRC.trim() == regionCode){
                            includeProduct = true;
                            break;
                        }
                    }
                }else if(String.isBlank(pbe.Product2.Region_Code__c)){
                    includeProduct = true;
                }
                if(includeProduct){
                    ProductRec = new Product2();
                    ProductRec.Id = pbe.Product2Id;
                    ProductRec.Name = pbe.Product2.Name;
                    ProductRec.ProductCode = pbe.Product2.ProductCode;
                    ProductRec.Description = pbe.Product2.Description;
                    ProductRec.Family = pbe.Product2.Family;
                    ProductList.add(ProductRec);
                    pbeList.add(pbe);
                }
            }
        }
                
        if(orderHasFullSystemProduct){
            resultWrapper.message = 'This Sales Order already has Full System Product added to it and hence no other Product can be added.';
            resultWrapperList.add(resultWrapper);
        }
        else if(ProductList != null && !ProductList.isEmpty()){
            resultWrapper.AvailableProductList = ProductList;
            resultWrapper.PricebookEntryList = pbeList;
            resultWrapperList.add(resultWrapper);
        }

        return resultWrapperList;
    }

    public class ProductsWrapper {
        @InvocableVariable(label = 'Available Products From Apex' description = 'Available Products From Apex')
        public List<Product2> AvailableProductList;
        @InvocableVariable(label = 'PricebookEntryList From Apex' description = 'Available Products From Apex')
        public List<PricebookEntry> PricebookEntryList;
        @InvocableVariable(label = 'Error Message From Apex' description = 'Error Message From Apex')
        public String message;
    }
}
public with sharing class BrightreeBillingHelper_Utils {

    // Initialize Ids for accounts, phys, and case
    // public static String getCaseAccountFields() {
    //     return ', Account.Id, Account.FirstName, Account.MiddleName, Account.LastName, Account.PersonBirthdate, Account.Payer_Status__c, Account.BrightreePTKey__c, Account.Partner_Start_Date__c, Account.FRS_Plan__c, Account.ZNumber__c, Account.SNumber__c, Account.MNumber__c, Account.HNumber__c, Account.PersonContactId, Account.WorkstationPatientID__c, Account.FRS_Plan__r.In_Network_Pay_Percentage__c, Account.FRS_Plan__r.BT_Id__c, Sex__c, Account.FRS_Plan__r.Auth_Req_d__c, Account.FRS_Plan__r.Brightree_Payer_Id__c, Account.FRS_Plan__r.Brightree_Payer_Id_CDx__c';
    // }

    // // Initialize Ids for accounts, phys, and case
    // public static String getCasePhysicianFields() {
    //     return ', Prescribing_Physician__r.Id, Prescribing_Physician__r.FirstName, Prescribing_Physician__r.MiddleName, Prescribing_Physician__r.LastName, Prescribing_Physician__r.MailingAddress, Prescribing_Physician__r.MailingStreet, Prescribing_Physician__r.MailingCountry, Prescribing_Physician__r.MailingCity, Prescribing_Physician__r.MailingPostalCode, Prescribing_Physician__r.MailingStateCode, Prescribing_Physician__r.MailingState, Prescribing_Physician__r.NPI__c, Prescribing_Physician__r.Phone, Prescribing_Physician__r.Fax ';
    // }

    // // Initialize Ids for accounts, phys, and case
    // public static String getCaseSalesOrdersChildQuery() {
    //     return (
    //         ', ('
    //             +' SELECT Id, Order__c,Delivery_Date_On_or_Before__c,EndDate,Reason_Code__c,AccountId,Type,Order__r.Prescribing_Physician__r.FirstName,Department__c,WIP_Status__c, Downcode_Reason__c, Order__r.Prescribing_Physician__r.MiddleName,Order__r.Prescribing_Physician__r.LastName,Order__r.Prescribing_Physician__r.MailingAddress, Order__r.Prescribing_Physician__r.MailingStreet,Order__r.Prescribing_Physician__r.MailingCountry,Order__r.Prescribing_Physician__r.MailingCity, Order__r.Prescribing_Physician__r.MailingPostalCode,Order__r.Prescribing_Physician__r.MailingState,Order__r.Prescribing_Physician__r.NPI__c,Order__r.Prescribing_Physician__r.Phone, Order__r.Prescribing_Physician__r.Fax '
    //             +' FROM Sales_Orders__r '
    //         +')'
    //     );
    // }

    // public static String getCaseSalesOrdersChildQuery() {
    //     return (
    //         ', ('
    //             +' SELECT Id, FirstName, MiddleName, LastName, MailingAddress, MailingStreet, MailingCountry, MailingCity, MailingPostalCode, MailingStateCode, MailingState, NPI__c, Phone, Fax FROM Contact WHERE Id=:conIds limit 1 '
    //             +' FROM Sales_Orders__r '
    //         +')'
    //     );
    // }

    // Initialize Ids for accounts, phys, and case
    public static List<Enum_Metadata__mdt> getEnumMetadataRecords() {
        return [SELECT MasterLabel, Enum_Value__c, Salesforce_Field__c, Salesforce_Key__c, Mapping_Field__c FROM Enum_Metadata__mdt];
    }

    public static Map<String, Object> mergeStringMaps(String strMap1, String strMap2) {
        Map<String, Object> map1 = (Map<String, Object>) JSON.deserializeUntyped(strMap1);
        Map<String, Object> map2 = (Map<String, Object>) JSON.deserializeUntyped(strMap2);

        return mergeMaps(map1, map2);
    }

    public static Map<String, Object> mergeMaps(Map<String, Object> map1, Map<String, Object> map2) {
        Map<String, Object> finalMap = new Map<String, Object>();

        for (String key : map1.keySet()) {
            finalMap.put(key, map1.get(key));
        }
        for (String key : map2.keySet()) {
            finalMap.put(key, map2.get(key));
        }
    
        return finalMap;
    }
}
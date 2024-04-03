public with sharing class CustomLookupFieldController {

    @AuraEnabled
    public static SObject getPredefinedRecord(Id predefinedRecordId, String sObjectApiName) {
        return Database.query('' +
                ' SELECT Id, Name' +
                ' FROM ' + sObjectApiName +
                ' WHERE Id =: predefinedRecordId');
    }

    @AuraEnabled(Cacheable=true)
    public static List<SObject> searchLookupData(String searchKey, String sObjectApiName) {
        String sWildCardText = '%' + searchKey + '%';
        return Database.query('' +
                ' SELECT Name' +
                ' FROM ' + sObjectApiName +
                ' WHERE Name LIKE :sWildCardText' +
                ' ORDER BY Name ASC' +
                ' LIMIT 100');
    }
}
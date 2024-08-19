public with sharing class Utils {

    @AuraEnabled(cacheable=true)
    public static Boolean inSandbox() {
        return (System.URL.getOrgDomainUrl()).getHost().contains('sandbox');
    }

    @AuraEnabled(cacheable=true)
    public static Id getRecordTypeIdByName(String objectName, String strRecordTypeName) {
        return  getObjectDescribe(objectName).getRecordTypeInfosByName().get(strRecordTypeName).getRecordTypeId();
    }

    @AuraEnabled(cacheable=true)
    public static Id getRecordTypeIdByDeveloperName(String objectName, String strRecordTypeDevName) {
        return  getObjectDescribe(objectName).getRecordTypeInfosByDeveloperName().get(strRecordTypeDevName).getRecordTypeId();
    }

    @AuraEnabled(cacheable=true)
    public static String getRecordTypeNameById(String objectName, Id strRecordTypeId) {
        return getObjectDescribe(objectName).getRecordTypeInfosById().get(strRecordTypeId).getName();
    }

    public static Schema.DescribeSObjectResult getObjectDescribe(String objectName) {
        return Schema.getGlobalDescribe().get(objectName).getDescribe();
    }

    public static Schema.DescribeSObjectResult getObjectDescribeByRecordId(Id recordId) {
        return recordId.getSobjectType().getDescribe();
    }

    public static Map<String, Id>  getRecordTypeMap(String objectName, List<String> allowedsRecordTypes) {
        Map<String, Id> allowedsRecordTypesMap = new Map<String, Id>();

        for(String recTypeName : allowedsRecordTypes){
            allowedsRecordTypesMap.put(recTypeName, getRecordTypeIdByDeveloperName(objectName, recTypeName));
        }

        return allowedsRecordTypesMap;
    }

}
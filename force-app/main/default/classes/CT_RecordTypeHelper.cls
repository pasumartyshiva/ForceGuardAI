/***********************************************************************************
    * @description A helper class to avoid unnecessary queries for RT ids <=> Developer Names
 ************************************************************************************/
public with sharing class CT_RecordTypeHelper {


    /****************************************************
    * @description Get list of record type from an object
    * @param sObjType                           - Name of sObject
    * @return Map<Id, Schema.RecordTypeInfo>    - map of recordtype by there ids
    *****************************************************/
    public static Map<Id, RecordType> getObjectRts(String sObjType) {
        Map<Id, Schema.RecordTypeInfo> rtMapById = new Map<Id, Schema.RecordTypeInfo>();
        Schema.DescribeSObjectResult d = Schema.getGlobalDescribe().get(sObjType).getDescribe();
        rtMapById = d.getRecordTypeInfosById();
        Map<Id, RecordType> mapRT = new Map<Id, RecordType>();
        for (Id rtID : rtMapById.keySet()) {
            RecordType rt = new RecordType();
            Schema.RecordTypeInfo rtSI = rtMapById.get(rtID);
            rt.Id = rtID;
            rt.DeveloperName = rtSI.developerName;
            rt.Name = rtSI.name;
            rt.IsActive = rtSI.active;
            mapRT.put(rtID, rt);
        }
        return mapRT;
    }

    /*******************************************************************************
    * @description Get list of record type from an object
    * @param sObjType                           - type of the sObject
    * @return Map<Id, Schema.RecordTypeInfo>    - map of recordtype by there ids
    **********************************************************************************/
    public Map<Id, RecordType> getObjectRts(Schema.SObjectType sObjType) {
        String sObjTypeName = sObjType.getDescribe().getName();
        Map<Id, RecordType> mapRtByIds = getObjectRts(sObjTypeName);
        return mapRtByIds;
    }

    /*******************************************************************************
    * @description Get map of record type from an object
    * @param sObjType                             - Name of sObject
    * @return Map<String, Schema.RecordTypeInfo>  - map of recordtype by there NAME
    **********************************************************************************/
    public static Map<String, Schema.RecordTypeInfo> getRTMappingDevName(String sObjType) {
        Map<String, Schema.RecordTypeInfo> rtMapByDevName = new Map<String, Schema.RecordTypeInfo>();
        Map<String, Schema.RecordTypeInfo> rtMapByDevNameUpperCased = new Map<String, Schema.RecordTypeInfo>();
        Schema.DescribeSObjectResult d = Schema.getGlobalDescribe().get(sObjType).getDescribe();
        rtMapByDevName = d.getRecordTypeInfosByDeveloperName();
        for (String rtname : rtMapByDevName.keySet()) {
            rtMapByDevNameUpperCased.put(rtname.toUpperCase(), rtMapByDevName.get(rtname));
        }
        return rtMapByDevNameUpperCased;

    }

    /*******************************************************************************
    * @description Get record type Id from the object name and the desired
    * record type developer name
    * @param sObjType      - Name of sObject
    * @param developerName - record type developer name
    * @return Id           - requested record type Id
    **********************************************************************************/
    public static Id getRTByDevName(String sObjType, String developerName) {
        String developerNameUpperCased = developerName.toUpperCase();
        Id recordTypeId = null;
        Map<String, Schema.RecordTypeInfo> rtMapByDeveloperName = getRTMappingDevName(sObjType);
        Schema.RecordTypeInfo rtByDeveloperName = rtMapByDeveloperName.get(developerNameUpperCased);
        if (rtByDeveloperName != null) {
            recordTypeId = rtByDeveloperName.getRecordTypeId();
        }
        return recordTypeId;
    }

    /*******************************************************************************
    * @description Get record type Id from the object name and the desired
    * record type developer name
    * @param sObjType   - V2==>type of the sObject
    * @param rtDevName  - record type developer name
    * @return Id        - requested record type Id
    **********************************************************************************/
    public Id getRTByDevName(Schema.SObjectType sObjType, String rtDevName) {
        String sObjTypeName = sObjType.getDescribe().getName();
        Id rtId = getRTByDevName(sObjTypeName, rtDevName);
        return rtId;
    }

    /******************************************************************************
    * @description Returns the Id of the record type for this object that
    * matches the developer name
    * @param  sObjName - sObject type name
    * @param  rtId     - id to find
    * @return String   - developer name
    *****************************************************************************/
    public String getRTNameById(final String sObjName, Id rtId) {
        String rtName = null;
        Map<Id, RecordType> rtsForType = getObjectRts(sObjName);
        RecordType rtInfo = rtsForType.get(rtId);
        if (rtInfo != null) {
            rtName = rtInfo.DeveloperName;
        }
        return rtName;
    }

    /*****************************************************************************
    * @description Returns the Id of the record type for this object that
    * matches the developer name
    * @param  sObjType - sObject type token
    * @param  rtId     - id to find
    * @return String   - developer name
    ******************************************************************************/
    public String getRTNameById(final Schema.SObjectType sObjType, Id rtId) {
        String sObjTypeName = sObjType.getDescribe().getName();
        String rtName = getRTNameById(sObjTypeName, rtId);
        return rtName;
    }
}
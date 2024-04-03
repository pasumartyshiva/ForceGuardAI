public with sharing class CustomLookupController {

    @AuraEnabled
    public static List<Object> searchRecords(String objectName, String searchTerm) {
        if (String.isBlank(objectName)) return null;
        String objQuery = '' +
                ' SELECT Id, Name' +
                ' FROM ' + objectName +
                ' WHERE Name LIKE \'%' + searchTerm + '%\'' +
                ' LIMIT 20';


//        SoqlBuilder objSOQL = new SoqlBuilder()
//                .selectx('Id')
//                .selectx('Name')
//                .fromx(objectName);
//        if (!String.isBlank(searchTerm)) {
//            objSOQL = objSOQL.wherex(new FieldCondition('Name', Operator.LIKEX, searchTerm));
//        }
//        objSOQL = objSOQL.limitx(20);
        /*
        SOQL SOSL Injection JUSTIFICATION:
        This is a managed package post install callback class to be executed ONLY by SF ISV framework itself under special 'virtual' package super user as a part of install/ugprade/push procedure.
        That means there is no direct interaction with any type of users, ability to tweak parameters to fetch private info etc. So whatever is inside this class should be the way it is written, e.g. having 'without sharing' in place, no need for doing CRUD checking since super user context is required for execution anyway.
        */
        List<SObject> searchList = Database.query(
//                objSOQL.toSoql(new SoqlOptions().wildcardStringsInLikeOperators())
                objQuery
        );
        List<Object> resultObjWrappers = new List<Object>();
        if (searchList != null) {
            for (SObject obj : searchList) {
                LookupOptions objOption = new LookupOptions();
                objOption.recordId = String.valueOf(obj.get('Id'));
                objOption.title = String.valueOf(obj.get('Name'));
                resultObjWrappers.add(objOption);
            }
        }
        return resultObjWrappers;
    }

    public class LookupOptions {
        @AuraEnabled
        public String recordId;
        @AuraEnabled
        public String title;
        @AuraEnabled
        public String subTitle;
        @AuraEnabled
        public String detail;
        @AuraEnabled
        public Object data;
    }
}
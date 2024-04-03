/**
 * @date 23.03.2023
 */
public with sharing class DepartmentMemberNewBtn {

    @AuraEnabled
    public static List<Contact> getContactsByAccountId(Id accountId, Id departmentId) {
        return ContactSelector.byAccountIdInAcr(accountId, departmentId);
    }

    @AuraEnabled
    public static List<Department__c> getDepartmentsByAccountId(Id accountId) {
        return DepartmentSelector.byAccountId(accountId);
    }

    @AuraEnabled
    public static String getAccountIdFromPredefinedContact(Id contactId) {
        return ContactSelector.byId(contactId)?.AccountId;
    }

    @AuraEnabled
    public static String getAccountIdFromPredefinedDepartment(Id departmentId) {
        return DepartmentSelector.byId(departmentId)?.Account__c;
    }

    @AuraEnabled
    public static List<Contact> getAllContactRecords() {
        return ContactSelector.getAllContacts();
    }

    @AuraEnabled
    public static List<Department__c> getAllDepartmentRecords() {
        return DepartmentSelector.getAllDepartments();
    }

    @AuraEnabled
    public static Department__c getDepartmentDataById(Id departmentId) {
        return DepartmentSelector.getDepartmentDataById(departmentId);
    }

    @AuraEnabled
    public static SObject getPredefinedRecord(Id predefinedRecordId, String sObjectName) {
        String query = 'SELECT Id, Name FROM ' + sObjectName + ' WHERE Id = :predefinedRecordId';
        return Database.query(query);
    }

    @AuraEnabled
    public static String saveRecord(Id contactId, Id departmentId) {
        Department_Member__c departmentMember = new Department_Member__c(
                Contact__c = contactId, Department__c = departmentId
        );
        insert departmentMember;
        return departmentMember.Id;
    }
}
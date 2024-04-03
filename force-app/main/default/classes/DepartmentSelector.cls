/**
 * @date 24.03.2023
 */
public with sharing class DepartmentSelector {

    public static List<Department__c> byAccountId(Id accountId) {
        return [
                SELECT Name
                FROM Department__c
                WHERE Account__c = :accountId
                ORDER BY Name ASC
        ];
    }

    public static Department__c byId(Id id) {
        return [
                SELECT Account__c
                FROM Department__c
                WHERE Id = :id
        ];
    }
    public static List<Department__c> getAllDepartments() {
        return [
                SELECT Name
                FROM Department__c
                ORDER BY Name ASC
                LIMIT 50000
        ];
    }

    public static Department__c getDepartmentDataById(Id departmentId) {
        return [
                SELECT Department__c
                FROM Department__c
                WHERE Id = :departmentId
                LIMIT 1
        ];
    }
}
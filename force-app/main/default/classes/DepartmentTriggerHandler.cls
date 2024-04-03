public with sharing class DepartmentTriggerHandler {
   
    /**
    * @description Verifies if the trigger is fired by an insert, and applies its logic before insertion
    * @author cdellac@penrodsoftware.com | 08-16-2021 
    * @param List<Event> newDepartments 
    * @param Boolean isBefore 
    * @param Boolean isInsert 
    **/
    public static void beforeInsert(List<Department__c> newDepartments, Boolean isBefore, Boolean isInsert) {
        
        if (isBefore) {
            if (isInsert) {
                beforeInsertVerifyDepartment(newDepartments);
            } 
        }
    }

     /**
    * @description Logic to apply before inserting new Events
    * @author cdellac@penrodsoftware.com | 08-16-2021 
    * @param List<Event> events 
    **/
    public static void beforeInsertVerifyDepartment(List<Department__c> departments) {

        Set<Id> accountIds = new Set<Id>();
        // Find all related Accounts
        for (Department__c department: departments) {
            if (department.Account__c != null) {
                accountIds.add(department.Account__c);
            }
        }

        // Get related Accounts' departments
        List<Department__c> relatedAccountsDepartments = [SELECT Id, 
                                                            Account__c, 
                                                            Department__c
                                                            FROM Department__c
                                                            WHERE Account__c IN :accountIds];

        // Create a map of Accounts to their respective Departments
        Map<Id, List<Department__c>> accountToDepartments = new Map<Id, List<Department__c>>();
        for (Department__c relatedDepartment: relatedAccountsDepartments) {
            List<Department__c> accountDepartments = accountToDepartments.get(relatedDepartment.Account__c);
            if (accountDepartments == null) {
                accountDepartments = new List<Department__c>();
            } 
            accountDepartments.add(relatedDepartment);
            accountToDepartments.put(relatedDepartment.Account__c, accountDepartments);
        }

        // Loop over the beforeInsert departments and find out if the account already has a department of the same type (Department__c)
        for (Department__c department: departments) {
            List<Department__c> accountDepartments = accountToDepartments.get(department.Account__c);
            if (accountDepartments != null) {
                for (Department__c accountRelatedDepartment: accountDepartments) {
                    if (accountRelatedDepartment.Department__c == department.Department__c) {
                        department.addError('This account already has a ' + department.Department__c + ' Department');
                        break;
                    }
                }
            }
        }
    }
}
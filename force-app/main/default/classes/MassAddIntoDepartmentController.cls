public with sharing class MassAddIntoDepartmentController {
    
    /**
    * @description Search related Contact for a given Hospital
    * @author cdellac@penrodsoftware.com | 07-28-2021 
    * @param String searchTerm 
    * @return List<Contact> Found contacts
    **/
    @AuraEnabled
    static public List<Contact> searchRecords(String searchTerm, Id accountId) {
        searchTerm = '%' + searchTerm.replaceAll('\\s+', '%') + '%';
        return getMatchingProviders(searchTerm, accountId);
    }

    /**
    * @description Returns the list of Providers matching the Search
    * @author cdellac@penrodsoftware.com | 07-28-2021 
    * @param String searchTerm 
    * @return List<Contact> 
    **/
    static private List<Contact> getMatchingProviders(String searchTerm, Id accountId) {
        return [SELECT Id, 
                        Name, 
                        NPI__c,
                        AccountId,
                        Account.Name,
                        RecordType.Name
                    FROM Contact
                    WHERE AccountId = :accountId AND
                        (Name LIKE :searchTerm OR 
                        NPI__c LIKE :searchTerm OR
                        Account.Name LIKE :searchTerm)];
    }


    /**
    * @description Create new Department Members based on received Contact Records
    * @author cdellac@penrodsoftware.com | 07-28-2021 
    * @param String jsonRecords 
    * @param String departmentId 
    * @return Integer 
    **/
    @AuraEnabled
    static public Integer addRecordsToDepartment(String jsonRecords, String departmentId) {

        List<Department_Member__c> departmentMembersToAdd = new List<Department_Member__c>();
        Map<Id, Department_Member__c> existingDepartmentMembers = getExistingDepartmentMembers(departmentId);

        List<Contact> contactRecords = (List<Contact>)JSON.deserialize(jsonRecords, List<Contact>.class);
        for (Contact contact: contactRecords) {

            Department_Member__c existingDepartmentMember = existingDepartmentMembers.get(contact.Id);
            // Only adding group members that don't existing in the group already
            if (existingDepartmentMember == null) {
                Department_Member__c gm = new Department_Member__c(
                    Department__c = departmentId,
                    Contact__c = contact.Id
                );
                departmentMembersToAdd.add(gm);
            }
        } 

        if (departmentMembersToAdd.size() > 0) {
            insert departmentMembersToAdd;
            return departmentMembersToAdd.size();
        }
        return 0;
     }

     /**
     * @description Finds the existing Department member of a given departmentId
     * @author cdellac@penrodsoftware.com | 07-28-2021 
     * @param Id departmentId 
     * @return Map<Id, Department_Member__c> 
     **/
     static private Map<Id, Department_Member__c> getExistingDepartmentMembers(Id departmentId) {
        
        // The return map of Department Members
        Map<Id, Department_Member__c> departmentMembersMap = new Map<Id, Department_Member__c>();

        List<Department_Member__c> departmentMembers = [SELECT Id, 
                    Contact__c
                FROM Department_Member__c
                WHERE Department__c = :departmentId];

        // Generate a Map out of the department members
        for (Department_Member__c dm: departmentMembers) {
            departmentMembersMap.put(dm.Contact__c, dm);
        }

        return departmentMembersMap;
    }

   
}
/**
 * @date 24.03.2023
 */
public with sharing class ContactSelector {

    public static List<Contact> byAccountIdInAcr(Id accountId, Id departmentId) {
        return [
                SELECT Name
                FROM Contact
                WHERE Id IN (SELECT ContactId FROM AccountContactRelation WHERE AccountId = :accountId)
                AND Id NOT IN (SELECT Contact__c FROM Department_Member__c WHERE Department__c = :departmentId)
                ORDER BY Name ASC
        ];
    }

    public static List<Contact> getAllContacts() {
        return [
                SELECT Name
                FROM Contact
                ORDER BY Name ASC
                LIMIT 50000
        ];
    }

    public static Contact byId(Id contactId) {
        return [
                SELECT AccountId
                FROM Contact
                WHERE Id = :contactId
        ];
    }
}
public inherited sharing class CT_GroupProvider {

    public static List<CT_Group__c> getGroupsByIds(Set<Id> groupIds) {
        return [
                SELECT Id, OwnerId
                FROM CT_Group__c
                WHERE Id IN :groupIds
        ];
    }

    public static List<CT_Group__c> getActiveGroupsByIds(Set<String> groupIds) {
        return [
                SELECT Id
                FROM CT_Group__c
                WHERE Id IN :groupIds
                AND CT_IsActive__c = TRUE
        ];
    }

    public static CT_Group__c getGroupWithRuleItemsById(String groupId) {
        List<CT_Group__c> grouping = [
                SELECT Id, CT_Logic__c, CT_Object__c, CT_IsRunningAddAllCalculation__c, CT_CalculateCreateSharing__c, CT_CalculateDeleteSharing__c, (
                        SELECT Id
                                , CT_Field__c
                                , CT_Operator__c
                                , CT_Value__c
                                , CT_OrderNumber__c
                        FROM Grouping_Rule_Items__r
                        ORDER BY CT_OrderNumber__c
                )
                FROM CT_Group__c
                WHERE Id = :groupId
                LIMIT 1
        ];
        return grouping[0];
    }
}
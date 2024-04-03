public inherited sharing class CT_UserInGroupProvider {

    public static List<CT_UserinGroup__c> getUserInGroupByJunction(Set<String> junctionIds) {
        return [
                SELECT CT_JunctionId__c
                FROM CT_UserinGroup__c
                WHERE CT_JunctionId__c IN :junctionIds
        ];
    }

}
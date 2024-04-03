public inherited sharing class CT_GroupMemberProvider {

    public static List<CT_GroupMember__c> getGroupMembersJunction(Set<String> junctionIds) {
        Set<String>exclusionJunctionIds = new Set<String>();
        for (String junction : junctionIds) {
            exclusionJunctionIds.add(junction + 'Exclusion');
        }
        return [
                SELECT RecordTypeId, CT_JunctionId__c
                FROM CT_GroupMember__c
                WHERE CT_JunctionId__c IN :junctionIds
                OR CT_JunctionId__c IN :exclusionJunctionIds
        ];
    }

    public static List<CT_GroupMember__c> getGroupMembersBySObjectIds(Set<String> sObjIds) {
        return [
                SELECT Id, CT_Account__c, CT_Opportunity__c, CT_Contact__c, CT_Group__c, CT_IsManual__c, CT_IsExclusion__c
                FROM CT_GroupMember__c
                WHERE CT_Account__c IN :sObjIds
                OR CT_Contact__c IN :sObjIds
                OR CT_Opportunity__c IN :sObjIds
        ];
    }

    public static List<CT_GroupMember__c> selectGroupMembersBySObjAndGroupId(Set<String> sObjIds, String groupingId) {
        return selectGroupMembersBySObjAndGroupId(sObjIds, new Set<String>{
                groupingId
        });
    }

    public static List<CT_GroupMember__c> selectGroupMembersBySObjAndGroupId(Set<String> sObjIds, Set<String> groupingIds) {
        return [
                SELECT Id, CT_Account__c, CT_Contact__c, CT_Opportunity__c, CT_IsManual__c, CT_IsExclusion__c, RecordTypeId
                FROM CT_GroupMember__c
                WHERE (
                        CT_Account__c IN :sObjIds
                        OR CT_Contact__c IN :sObjIds
                        OR CT_Opportunity__c IN :sObjIds)
                AND CT_Group__c IN :groupingIds
        ];
    }
}
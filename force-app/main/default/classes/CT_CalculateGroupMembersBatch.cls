public with sharing class CT_CalculateGroupMembersBatch implements Database.Batchable<SObject>, Database.Stateful {

    private final String query;
    private CT_Group__c grouping;

    public CT_CalculateGroupMembersBatch(String query, CT_Group__c grouping) {
        this.query = query;
        this.grouping = grouping;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<CT_GroupMember__c> groupMembersToInsert = new List<CT_GroupMember__c>();
        Set<Id> sObjectIds = new Set<Id>();
        Map<Id, SObject> sObjectsByIds = new Map<Id, SObject>((List<SObject>) scope);
        sObjectIds.addAll(sObjectsByIds.keySet());

        Set<Id> alreadyAddedSObjectIds = getAlreadyAddedSObjectIds(sObjectIds);
        for (SObject sObj : scope) {
            if (alreadyAddedSObjectIds.contains(sObj.Id)) continue;

            CT_GroupMember__c member = new CT_GroupMember__c(
                    CT_Group__c = grouping.Id,
                    RecordTypeId = CT_GroupingSharingService.groupMemberRTIdBySObjectName.get(grouping.CT_Object__c)
            );
            member.put(CT_GroupingSharingService.groupMemberSObjFieldIdBySObjectName.get(grouping.CT_Object__c), sObj.Id);
            groupMembersToInsert.add(member);
        }
        if (!groupMembersToInsert.isEmpty()) {
            insert groupMembersToInsert;
        }
    }

    public void finish(Database.BatchableContext bc) {
        // set flag that job finished in case of recalculating
        if (this.grouping.CT_IsRunningAddAllCalculation__c == true) {
            this.grouping.CT_IsRunningAddAllCalculation__c = false;
            update this.grouping;
        }
    }

    private Set<Id> getAlreadyAddedSObjectIds(Set<Id> sObjIds) {
        String query = '' +
                ' SELECT Id, ' + CT_GroupingSharingService.groupMemberSObjFieldIdBySObjectName.get(grouping.CT_Object__c) +
                ' FROM CT_GroupMember__c' +
                ' WHERE ' + CT_GroupingSharingService.groupMemberSObjFieldIdBySObjectName.get(grouping.CT_Object__c) + ' IN :sObjIds' +
                ' AND CT_Group__c = \'' + grouping.Id + '\'' +
                ' AND RecordTypeId = \'' + CT_GroupingSharingService.groupMemberRTIdBySObjectName.get(grouping.CT_Object__c) + '\'';
        List<CT_GroupMember__c> groupMembers = Database.query(query);
        Set<Id> result = CT_GroupingSharingService.getIdsFromField(groupMembers, CT_GroupingSharingService.groupMemberSObjFieldIdBySObjectName.get(grouping.CT_Object__c));
        return result;
    }
}
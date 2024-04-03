public without sharing class CT_GroupingSharingService {

    public static final String accountLabel = String.valueOf(Account.class);
    public static final String contactLabel = String.valueOf(Contact.class);
    public static final String opportunityLabel = String.valueOf(Opportunity.class);
    public static final String groupMemberLabel = String.valueOf(CT_GroupMember__c.class);

    public static final String junctionIdLabel = String.valueOf(CT_GroupMember__c.CT_JunctionId__c);

    public static final String ACCESS_READ = 'Read';

    public static final Id accountGroupMemberRT = CT_RecordTypeHelper.getRTByDevName(groupMemberLabel, 'CT_Account_Group_Member');
    public static final Id contactGroupMemberRT = CT_RecordTypeHelper.getRTByDevName(groupMemberLabel, 'CT_Contact_Group_Member');
    public static final Id opportunityGroupMemberRT = CT_RecordTypeHelper.getRTByDevName(groupMemberLabel, 'CT_Opportunity_Group_Member');

    private static Integer MAX_TRIGGER_RECORDS = 100;
    public static Integer BATCH_SCOPE_SIZE = 200;
    public static Integer DEL_BATCH_SCOPE_SIZE = 200;

    public static final Map<String, Id> groupMemberRTIdBySObjectName = new Map<String, Id>{
            accountLabel => CT_GroupingSharingService.accountGroupMemberRT,
            contactLabel => CT_GroupingSharingService.contactGroupMemberRT,
            opportunityLabel => CT_GroupingSharingService.opportunityGroupMemberRT
    };

    public static final Map<Id, String> sObjectNameByGroupMemberRTId = new Map<Id, String>{
            CT_GroupingSharingService.accountGroupMemberRT => accountLabel,
            CT_GroupingSharingService.contactGroupMemberRT => contactLabel,
            CT_GroupingSharingService.opportunityGroupMemberRT => opportunityLabel
    };

    public static final Map<String, String> groupMemberSObjFieldIdBySObjectName = new Map<String, String>{
            accountLabel => String.valueOf(CT_GroupMember__c.CT_Account__c),
            contactLabel => String.valueOf(CT_GroupMember__c.CT_Contact__c),
            opportunityLabel => String.valueOf(CT_GroupMember__c.CT_Opportunity__c)
    };


    static {
        CT_GroupingOrgSettings__c groupingOrgSetting = CT_GroupingOrgSettings__c.getOrgDefaults();
        if (groupingOrgSetting.MaxTriggerRecords__c != null) {
            MAX_TRIGGER_RECORDS = Integer.valueOf(groupingOrgSetting.MaxTriggerRecords__c);
        }
        if (groupingOrgSetting.BatchScopeSize__c != null) {
            BATCH_SCOPE_SIZE = Integer.valueOf(groupingOrgSetting.BatchScopeSize__c);
        }
        if (groupingOrgSetting.DeleteBatchScopeSize__c != null) {
            DEL_BATCH_SCOPE_SIZE = Integer.valueOf(groupingOrgSetting.DeleteBatchScopeSize__c);
        }
    }

    /***************************
    TRIGGER FUNCTIONS
    ****************************/

    /**********
    GroupMember trigger functions
    **********/

    public static void validateGroupMemberUniqueness(List<CT_GroupMember__c> records) {
        List<CT_GroupMember__c> groupMembers = new List<CT_GroupMember__c>();
        Set<String> junctionIds = new Set<String>();
        for (CT_GroupMember__c member : records) {
            if (member.CT_Group__c != null) {
                if (member.RecordTypeId == accountGroupMemberRT && member.CT_Account__c != null) {
                    groupMembers.add(member);
                    junctionIds.add('' + member.CT_Group__c + member.CT_Account__c);
                } else if (member.RecordTypeId == contactGroupMemberRT && member.CT_Contact__c != null) {
                    groupMembers.add(member);
                    junctionIds.add('' + member.CT_Group__c + member.CT_Contact__c);
                } else if (member.RecordTypeId == opportunityGroupMemberRT && member.CT_Opportunity__c != null) {
                    groupMembers.add(member);
                    junctionIds.add('' + member.CT_Group__c + member.CT_Opportunity__c);
                }
            }
        }

        List<CT_GroupMember__c> existedMembers = CT_GroupMemberProvider.getGroupMembersJunction(junctionIds);
        Set<String> sameJunctionIds = new Set<String>();
        for (CT_GroupMember__c member : existedMembers) {
            sameJunctionIds.add(member.CT_JunctionId__c.contains('Exclusion') ? member.CT_JunctionId__c.remove('Exclusion') : member.CT_JunctionId__c);
        }

        Set<String> newJunctionIds = new Set<String>();
        for (CT_GroupMember__c member : groupMembers) {
            String baseJunctionId = member.CT_JunctionId__c.contains('Exclusion') ? member.CT_JunctionId__c.remove('Exclusion') : member.CT_JunctionId__c;
            if (sameJunctionIds.contains(baseJunctionId)) {
                String sObjectName = sObjectNameByGroupMemberRTId.get(member.RecordTypeId);
                String sObjectId = (String) member.get(groupMemberSObjFieldIdBySObjectName.get(sObjectName));

                String errorText = String.format(sObjectName + ' ({0}) already has GroupMember in Group ({1})', new List<String>{
                        sObjectId, member.CT_Group__c
                });
                member.addError(errorText);
            } else if (newJunctionIds.contains(baseJunctionId)) {
                member.addError('Duplicate');
            } else {
                newJunctionIds.add(baseJunctionId);
            }
        }
    }

    public static void validateGroupMemberUniqueness(List<CT_GroupMember__c> records, Map<Id, CT_GroupMember__c> oldMap) {
        List<CT_GroupMember__c> groupMembers = new List<CT_GroupMember__c>();
        for (CT_GroupMember__c member : records) {
            if (member.CT_JunctionId__c != oldMap.get(member.Id).CT_JunctionId__c) {
                groupMembers.add(member);
            }
        }
        validateGroupMemberUniqueness(groupMembers);
    }

    /**********
    UserInGroup trigger functions
    **********/

    public static void validateUserInGroupUniqueness(List<CT_UserinGroup__c> records) {
        Set<String> junctionIds = getFieldValues(records, junctionIdLabel);

        List<CT_UserinGroup__c> existedUserInGroups = CT_UserInGroupProvider.getUserInGroupByJunction(junctionIds);
        Set<String> sameJunctionIds = getFieldValues(existedUserInGroups, junctionIdLabel);

        for (CT_UserinGroup__c userInGroup : records) {
            if (sameJunctionIds.contains(userInGroup.CT_JunctionId__c)) {
                String errorText = String.format('User ({0}) already assigned to Group ({1})', new List<String>{
                        userInGroup.CT_User__c, userInGroup.CT_Group__c
                });
                userInGroup.addError(errorText);
            }
        }
    }

    public static void preventUserChanging(List<CT_UserinGroup__c> records, Map<Id, CT_UserinGroup__c> oldMap) {
        for (CT_UserinGroup__c userInGroup : records) {
            if (userInGroup.CT_User__c != oldMap.get(userInGroup.Id).CT_User__c && oldMap.get(userInGroup.Id).CT_User__c != null) {
                String errorText = 'You cannot change CT_User__c on userInGroup object delete and create new one instead';
                userInGroup.addError(errorText);
            }
        }
    }

    public static void preventOwnerUITDeletion(List<CT_UserinGroup__c> records) {
        Set<Id> groupIds = getIdsFromField(records, String.valueOf(CT_UserinGroup__c.CT_Group__c));

        Map<Id, CT_Group__c> groupByIds = new Map<Id, CT_Group__c>(CT_GroupProvider.getGroupsByIds(groupIds));
        for (CT_UserinGroup__c userInGroup : records) {
            if (groupByIds.get(userInGroup.CT_Group__c).OwnerId == userInGroup.CT_User__c) {
                userInGroup.addError('User in Group record for Group Owner can`t be deleted.');
            }
        }
    }

    public static void createSharesForNewUser(List<CT_UserinGroup__c> records) {
        List<CT_UserinGroup__c> recordsForShares = filterInActiveRecords(filterEmptyRecords(records));
        setSharesToGroups(recordsForShares);
    }

    public static void deleteSharesForUser(List<CT_UserinGroup__c> records) {
        Set<Id> userIds = getIdsFromField(records, String.valueOf(CT_UserinGroup__c.CT_User__c));
        Set<Id> groupIds = getIdsFromField(records, String.valueOf(CT_UserinGroup__c.CT_Group__c));

        Map<Id, Map<Id, CT_Group__Share>> groupSharesByGroupIdsByUserIds = new Map<Id, Map<Id, CT_Group__Share>>();
        List<CT_Group__Share> groupShares = [
                SELECT Id, ParentId, UserOrGroupId
                FROM CT_Group__Share
                WHERE UserOrGroupId IN :userIds
                AND ParentId IN :groupIds
                AND RowCause = :Schema.CT_Group__Share.RowCause.Manual
                AND AccessLevel = :ACCESS_READ
        ];
        for (CT_Group__Share share : groupShares) {
            if (!groupSharesByGroupIdsByUserIds.containsKey(share.UserOrGroupId)) {
                groupSharesByGroupIdsByUserIds.put(share.UserOrGroupId, new Map<Id, CT_Group__Share>());
            }
            groupSharesByGroupIdsByUserIds.get(share.UserOrGroupId).put(share.ParentId, share);
        }

        List<CT_Group__Share> sharesToDelete = new List<CT_Group__Share>();
        for (CT_UserinGroup__c userInGroup : records) {
            if (groupSharesByGroupIdsByUserIds.containsKey(userInGroup.CT_User__c)
                    && groupSharesByGroupIdsByUserIds.get(userInGroup.CT_User__c).containsKey(userInGroup.CT_Group__c)) {
                sharesToDelete.add(groupSharesByGroupIdsByUserIds.get(userInGroup.CT_User__c).get(userInGroup.CT_Group__c));
            }
        }
        delete sharesToDelete;
    }

    /**********
    Group trigger functions
    **********/

    public static void checkIfChangingObjectPossible(List<CT_Group__c> records, Map<Id, CT_Group__c> oldMap) {
        Set<Id> groupIds = new Set<Id>();
        for (CT_Group__c grouping : records) {
            if (grouping.CT_Object__c != oldMap.get(grouping.Id).CT_Object__c
                    && oldMap.get(grouping.Id).CT_Object__c != null) {
                groupIds.add(grouping.Id);
            }
        }
        if (groupIds.isEmpty()) return;

        Set<Id> groupIdsWithMembers = new Set<Id>();
        Set<Id> groupIdsWithRuleItems = new Set<Id>();
        for (CT_Group__c grouping : [
                SELECT Id, (
                        SELECT Id
                        FROM Group_Members__r
                        LIMIT 1
                ), (
                        SELECT Id
                        FROM Grouping_Rule_Items__r
                        LIMIT 1
                )
                FROM CT_Group__c
                WHERE Id IN :groupIds
        ]) {
            if (!grouping.Group_Members__r.isEmpty()) {
                groupIdsWithMembers.add(grouping.Id);
            }
            if (!grouping.Grouping_Rule_Items__r.isEmpty()) {
                groupIdsWithRuleItems.add(grouping.Id);
            }
        }

        for (CT_Group__c grouping : records) {
            if (groupIdsWithMembers.contains(grouping.Id)) {
                grouping.addError('Group Object cannot be changed, because there are related Group Members.');
            } else if (groupIdsWithRuleItems.contains(grouping.Id)) {
                grouping.addError('Group Object cannot be changed, because there are related Related Group Items.');
            }
        }
    }

    public static void createUserInGroupForOwner(List<CT_Group__c> records) {
        List<CT_UserinGroup__c> userInGroups = new List<CT_UserinGroup__c>();
        for (CT_Group__c grouping : records) {
            userInGroups.add(new CT_UserinGroup__c(CT_User__c = grouping.OwnerId, CT_Group__c = grouping.Id));
        }
        insert userInGroups;
    }

    /**********
    SObject trigger functions
    **********/

    public static void deleteGroupMembers(List<SObject> records) {
        List<CT_GroupMember__c> members = CT_GroupMemberProvider.getGroupMembersBySObjectIds(getFieldValues(records, 'Id'));
        if (members.size() >= MAX_TRIGGER_RECORDS) {
            CT_DeleteEmptyGroupMembersBatch.schedule();
        } else if (!members.isEmpty()) {
            delete members;
        }
    }

    /**********
    Common functions
    **********/

    public static void setSharesToGroups(List<CT_UserinGroup__c> userInGroups) {
        Set<Id> userIds = getIdsFromField(userInGroups, String.valueOf(CT_UserinGroup__c.CT_User__c));
        Set<Id> groupIds = getIdsFromField(userInGroups, String.valueOf(CT_UserinGroup__c.CT_Group__c));

        Map<Id, CT_Group__c> groupByIds = new Map<Id, CT_Group__c>(CT_GroupProvider.getGroupsByIds(groupIds));
        Map<Id, Set<Id>> groupWithAccessIdsByUserIds = UserProvider.getGroupWithAccessIdsByUserIds(userIds, groupIds);

        List<CT_Group__Share> groupShares = new List<CT_Group__Share>();
        for (CT_UserinGroup__c userInGroup : userInGroups) {
            if (groupByIds.get(userInGroup.CT_Group__c).OwnerId == userInGroup.CT_User__c) continue;
            if (groupWithAccessIdsByUserIds.containsKey(userInGroup.CT_User__c) && groupWithAccessIdsByUserIds.get(userInGroup.CT_User__c).contains(userInGroup.CT_Group__c)) continue;
            groupShares.add(new CT_Group__Share(
                    AccessLevel = ACCESS_READ,
                    RowCause = Schema.CT_Group__Share.RowCause.Manual,
                    ParentId = userInGroup.CT_Group__c,
                    UserOrGroupId = userInGroup.CT_User__c
            ));
        }
        insert groupShares;
    }

    public static Set<String> getFieldValues(List<SObject> sObjects, String fieldName) {
        Set<String> fieldValues = new Set<String>();
        for (SObject sObj : sObjects) {
            String field = (String) sObj.get(fieldName);
            if (field != null) fieldValues.add(field);
        }
        return fieldValues;
    }

    public static Set<Id> getIdsFromField(List<SObject> sObjects, String parentFieldName) {
        Set<Id> idFromFields = new Set<Id>();
        for (SObject sObj : sObjects) {
            Id idValue = (Id) sObj.get(parentFieldName);
            if (idValue != null) idFromFields.add(idValue);
        }
        return idFromFields;
    }

    private static List<CT_UserinGroup__c> filterEmptyRecords(List<CT_UserinGroup__c> records) {
        List<CT_UserinGroup__c> filteredRecords = new List<CT_UserinGroup__c>();
        for (CT_UserinGroup__c userinGroup : records) {
            if (userinGroup.CT_Group__c != null && userinGroup.CT_User__c != null) {
                filteredRecords.add(userinGroup);
            }
        }
        return filteredRecords;
    }

    private static List<CT_UserinGroup__c> filterInActiveRecords(List<CT_UserinGroup__c> records) {
        List<CT_UserinGroup__c> filteredRecords = new List<CT_UserinGroup__c>();
        Set<Id> activeGroupsIds = new Map<Id, CT_Group__c>(CT_GroupProvider.getActiveGroupsByIds(getFieldValues(records, String.valueOf(CT_UserinGroup__c.CT_Group__c)))).keySet();
        Set<Id> activeUserIds = new Map<Id, User>(UserProvider.getActiveUsersById(getFieldValues(records, String.valueOf(CT_UserinGroup__c.CT_User__c)))).keySet();

        for (CT_UserinGroup__c userInGroup : records) {
            if (activeGroupsIds.contains(userInGroup.CT_Group__c) && activeUserIds.contains(userInGroup.CT_User__c)) {
                filteredRecords.add(userInGroup);
            }
        }
        return filteredRecords;
    }
}
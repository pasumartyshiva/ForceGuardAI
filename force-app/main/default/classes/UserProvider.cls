public with sharing class UserProvider {
    public static Map<Id, User> getActiveUsersById(Set<String> userIds) {
        return new Map<Id, User>([
                SELECT Id
                FROM User
                WHERE Id IN :userIds
                AND IsActive = TRUE
        ]);
    }

    public static Map<Id, User> getUsersById(Set<Id> userIds) {
        return new Map<Id, User>([
                SELECT Id, ManagerId, IsActive
                FROM User
                WHERE Id IN :userIds
//                AND IsActive = TRUE
        ]);
    }

    public static Map<Id, User> getActiveUsersById(Set<Id> userIds) {
        return new Map<Id, User>([
                SELECT Id, ManagerId
                FROM User
                WHERE Id IN :userIds
                AND IsActive = TRUE
        ]);
    }

    public static Map<Id, User> getUsersWithSubordinatesById(Set<Id> userIds) {
        return new Map<Id, User>([
                SELECT Id, ManagerId, (
                        SELECT Id
                        FROM ManagedUsers
                        WHERE IsActive = TRUE
                        LIMIT 1
                )
                FROM User
                WHERE Id IN :userIds
//                AND IsActive = TRUE
        ]);
    }

    public static Map<Id, User> getActiveUsersWithSubordinatesById(Set<Id> userIds) {
        return new Map<Id, User>([
                SELECT Id, ManagerId, (
                        SELECT Id
                        FROM ManagedUsers
                        WHERE IsActive = TRUE
                        LIMIT 1
                )
                FROM User
                WHERE Id IN :userIds
                AND IsActive = TRUE
        ]);
    }

    public static Map<Id, User> getSubordinatesUsingManagerIdById(Set<Id> userIds) {
        return new Map<Id, User>([
                SELECT Id, ManagerId, (
                        SELECT Id
                        FROM ManagedUsers
//                        WHERE IsActive = TRUE
                        LIMIT 1
                )
                FROM User
                WHERE ManagerId IN :userIds
//                AND IsActive = TRUE
        ]);
    }

    public static Map<Id, User> getActiveSubordinatesUsingManagerIdById(Set<Id> userIds) {
        return new Map<Id, User>([
                SELECT Id, ManagerId, (
                        SELECT Id
                        FROM ManagedUsers
                        WHERE IsActive = TRUE
                        LIMIT 1
                )
                FROM User
                WHERE ManagerId IN :userIds
                AND IsActive = TRUE
        ]);
    }

    public static Map<Id, Set<Id>> getGroupWithAccessIdsByUserIds(Set<Id> userIds, Set<Id> groupIds) {
        Map<Id, Set<Id>> groupWithAccessIdsByUserIds = new Map<Id, Set<Id>>();
        for (CT_Group__Share share : [
                SELECT UserOrGroupId, ParentId
                FROM CT_Group__Share
                WHERE UserOrGroupId IN :userIds
                AND ParentId IN :groupIds
                AND AccessLevel IN ('Read', 'Edit')
        ]) {
            if (!groupWithAccessIdsByUserIds.containsKey(share.UserOrGroupId)) {
                groupWithAccessIdsByUserIds.put(share.UserOrGroupId, new Set<Id>());
            }
            groupWithAccessIdsByUserIds.get(share.UserOrGroupId).add(share.ParentId);
        }
        return groupWithAccessIdsByUserIds;
    }
}
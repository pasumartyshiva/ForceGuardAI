public without sharing class HierarchySharingService {
    private static final String MANUAL_SHARE = String.valueOf(Schema.Field_Coaching_Report__Share.RowCause.Manual);
    private static final String OWNER_SHARE = String.valueOf(Schema.Field_Coaching_Report__Share.RowCause.Owner);
    private static final String EDIT_ACCESS = 'Edit';
    private static final String FCR_LABEL = String.valueOf(Field_Coaching_Report__c.class);

    public static void createSharingBasedOnUser(List<User> users, Map<Id, User> oldMap) {
        List<User> usersToCalculate = new List<User>();
        List<User> activatedUsersToCalculate = new List<User>();
        for (User userToCalculate : users) {
            if (userToCalculate.IsActive && !oldMap.get(userToCalculate.Id).IsActive) {
                activatedUsersToCalculate.add(userToCalculate);
            }
            if (userToCalculate.IsActive && userToCalculate.ManagerId != oldMap.get(userToCalculate.Id).ManagerId) {
                usersToCalculate.add(userToCalculate);
            }
        }

        if (!isSharingPossible(FCR_LABEL)) return;//go async if more new obj will be added
        if (!usersToCalculate.isEmpty()) {
            Set<Id> userIds = CT_GroupingSharingService.getIdsFromField(usersToCalculate, 'Id');
            createSharing(userIds);
        }
        if (!activatedUsersToCalculate.isEmpty()) {
            Set<Id> userIds = CT_GroupingSharingService.getIdsFromField(activatedUsersToCalculate, 'Id');
            futureCreateSharing(userIds);
        }
    }

    @Future
    public static void futureCreateSharing(Set<Id> userIds) {
        createSharing(userIds);
    }

    public static void createSharing(Set<Id> userIds) {
        UserHierarchySelector userSelector = new UserHierarchySelector(userIds, true);

        Set<Id> ownerIds = new Set<Id>();
        for (Id userId : userIds) {
            UserWrapper wrapper = userSelector.findUserInHierarchy(userId);
            ownerIds.addAll(wrapper.getAllSubordinateIds());
            ownerIds.add(userId);
        }

        SObjectService sObjectService = getRelevantClassObject(FCR_LABEL);

        List<SObject> sObjectToShare = sObjectService.selectSObjectsByOwnerIds(ownerIds);
        Set<Id> sObjectToShareIds = CT_GroupingSharingService.getIdsFromField(sObjectToShare, 'Id');

        createSharing(userSelector, sObjectService, sObjectToShareIds);
    }

    public static void createSharing(List<SObject> sObjectToShare, Map<Id, SObject> oldMap) {
        List<SObject> recordsWithChangedOwner = new List<SObject>();
        for (SObject updatedRecord : sObjectToShare) {
            if (updatedRecord.get('OwnerId') != oldMap.get(updatedRecord.Id).get('OwnerId')) {
                recordsWithChangedOwner.add(updatedRecord);
            }
        }
        if (!recordsWithChangedOwner.isEmpty()) {
            createSharing(recordsWithChangedOwner);
        }
    }

    public static void createSharing(List<SObject> sObjectToShare) {
        String sObjectApiName = sObjectToShare[0].Id.getSobjectType().getDescribe().getName();
        if (!isSharingPossible(sObjectApiName)) return;

        Set<Id> ownerIds = CT_GroupingSharingService.getIdsFromField(sObjectToShare, 'OwnerId');
        Set<Id> sObjectToShareIds = CT_GroupingSharingService.getIdsFromField(sObjectToShare, 'Id');

        UserHierarchySelector userSelector = new UserHierarchySelector(ownerIds, true);
        SObjectService sObjectService = getRelevantClassObject(sObjectApiName);

        createSharing(userSelector, sObjectService, sObjectToShareIds);
    }

    private static void createSharing(UserHierarchySelector userSelector, SObjectService sObjectService, Set<Id> sObjectToShareIds) {
        Map<String, SObject> manualShareByUserIdObjId = getShareByUserIdObjId(sObjectService.selectManualShares(userSelector.allUsersIds, sObjectToShareIds));
        Map<String, SObject> ownerShareByUserIdObjId = getShareByUserIdObjId(sObjectService.selectOwnerShares(userSelector.allUsersIds, sObjectToShareIds));

        List<SObject> sharesForCreation = new List<SObject>();
        for (SObject ownerShare : ownerShareByUserIdObjId.values()) {
            String ownerId = (String) ownerShare.get('UserOrGroupId');
            String objId = (String) ownerShare.get('ParentId');
            if (userSelector.allUsersByIds.get(ownerId).ManagerId == null) continue;
            sharesForCreation.addAll(getSharesForCreation(sObjectService, userSelector.allUsersByIds, manualShareByUserIdObjId, ownerId, objId));
        }

        if (!sharesForCreation.isEmpty()) {
            Database.insert(sharesForCreation, false);
        }
    }

    private static List<SObject> getSharesForCreation(SObjectService sObjectService, Map<Id, User> activeUsersByIds, Map<String, SObject> manualShareByUserIdObjId, String subordinateId, String objId) {
        List<SObject> createdShares = new List<SObject>();
        Id managerId = activeUsersByIds.get(subordinateId).ManagerId;
        if (!activeUsersByIds.containsKey(managerId)) return createdShares;

        if (!manualShareByUserIdObjId.containsKey('' + managerId + objId)) {
            SObject newShare = sObjectService.createManualShare(managerId, objId, EDIT_ACCESS);
            createdShares.add(newShare);
            manualShareByUserIdObjId.put('' + managerId + objId, newShare);
        }
        if (activeUsersByIds.get(managerId).ManagerId != null) {
            createdShares.addAll(getSharesForCreation(sObjectService, activeUsersByIds, manualShareByUserIdObjId, managerId, objId));
        }
        return createdShares;
    }

    public static void deleteSharingBasedOnUser(List<User> users, Map<Id, User> oldMap) {
        List<User> usersToCalculate = new List<User>();
        for (User userToCalculate : users) {
            if (userToCalculate.IsActive && userToCalculate.ManagerId != oldMap.get(userToCalculate.Id).ManagerId) {
                usersToCalculate.add(userToCalculate);
            }
        }

        //go async if more new obj will be added
        if (!usersToCalculate.isEmpty()) {
            Set<Id> userIds = CT_GroupingSharingService.getIdsFromField(usersToCalculate, 'Id');
            deleteSharing(userIds);
        }
    }

    public static void deleteSharingBasedOnDeactivatedUser(List<User> users, Map<Id, User> oldMap) {
        List<User> deactivatedUsersToCalculate = new List<User>();
        for (User userToCalculate : users) {
            if (!userToCalculate.IsActive && oldMap.get(userToCalculate.Id).IsActive) {
                deactivatedUsersToCalculate.add(userToCalculate);
            }
        }
        if (!deactivatedUsersToCalculate.isEmpty()) {
            Set<Id> userIds = CT_GroupingSharingService.getIdsFromField(deactivatedUsersToCalculate, 'Id');
            futureDeleteSharing(userIds);
        }
    }

    @Future
    public static void futureDeleteSharing(Set<Id> userIds) {
        deleteSharing(userIds);
    }

    public static void deleteSharing(Set<Id> userIds) {
        UserHierarchySelector userSelector = new UserHierarchySelector(userIds, false);

        Set<Id> ownerIds = new Set<Id>();
        for (Id userId : userIds) {
            UserWrapper wrapper = userSelector.findUserInHierarchy(userId);
            ownerIds.addAll(wrapper.getAllSubordinateIds());
            ownerIds.add(userId);
        }

        SObjectService sObjectService = getRelevantClassObject(FCR_LABEL);

        List<SObject> sObjectToShare = sObjectService.selectSObjectsByOwnerIds(ownerIds);
        Set<Id> sObjectToCalculateShareIds = CT_GroupingSharingService.getIdsFromField(sObjectToShare, 'Id');

        Map<String, SObject> manualShareByUserIdObjId = getShareByUserIdObjId(sObjectService.selectManualShares(userSelector.allUsersIds, sObjectToCalculateShareIds));

        Map<String, SObject> originalShareByUserIdObjId = new Map<String, SObject>();
        originalShareByUserIdObjId.putAll(getShareByUserIdObjId(sObjectService.selectManualShares(userIds, sObjectToCalculateShareIds)));
        originalShareByUserIdObjId.putAll(getShareByUserIdObjId(sObjectService.selectOwnerShares(userIds, sObjectToCalculateShareIds)));

        deleteSharing(userSelector, sObjectService, manualShareByUserIdObjId, originalShareByUserIdObjId);
    }

    public static void deleteSharing(List<SObject> sObjectToDeleteShare, Map<Id, SObject> oldMap) {
        List<SObject> recordsWithChangedOwner = new List<SObject>();
        for (SObject updatedRecord : sObjectToDeleteShare) {
            if (updatedRecord.get('OwnerId') != oldMap.get(updatedRecord.Id).get('OwnerId')) {
                recordsWithChangedOwner.add(updatedRecord);
            }
        }
        if (!recordsWithChangedOwner.isEmpty()) {
            deleteSharing(recordsWithChangedOwner);
        }
    }

    public static void deleteSharing(List<SObject> sObjectToDeleteShare) {
        String sObjectApiName = sObjectToDeleteShare[0].Id.getSobjectType().getDescribe().getName();

        Set<Id> ownerIds = CT_GroupingSharingService.getIdsFromField(sObjectToDeleteShare, 'OwnerId');
        Set<Id> sObjectToCalculateShareIds = CT_GroupingSharingService.getIdsFromField(sObjectToDeleteShare, 'Id');

        UserHierarchySelector userSelector = new UserHierarchySelector(ownerIds, false);
        SObjectService sObjectService = getRelevantClassObject(sObjectApiName);

        Map<String, SObject> manualShareByUserIdObjId = getShareByUserIdObjId(sObjectService.selectManualShares(userSelector.allUsersIds, sObjectToCalculateShareIds));
        Map<String, SObject> ownerShareByUserIdObjId = getShareByUserIdObjId(sObjectService.selectOwnerShares(userSelector.allUsersIds, sObjectToCalculateShareIds));

        deleteSharing(userSelector, sObjectService, manualShareByUserIdObjId, ownerShareByUserIdObjId);
    }

    private static void deleteSharing(UserHierarchySelector userSelector, SObjectService sObjectService, Map<String, SObject> manualShareToCalculateByUserIdObjId, Map<String, SObject> originalShareByUserIdObjId) {
        List<SObject> sharesForDeletion = new List<SObject>();
        for (SObject originalShare : originalShareByUserIdObjId.values()) {
            String ownerId = (String) originalShare.get('UserOrGroupId');
            String objId = (String) originalShare.get('ParentId');
            sharesForDeletion.addAll(getSharesForDeletion(sObjectService, userSelector.allUsersByIds, manualShareToCalculateByUserIdObjId, ownerId, objId));

            if (originalShare.get('RowCause') != null && originalShare.get('RowCause') == MANUAL_SHARE) sharesForDeletion.add(originalShare);
        }
        if (!sharesForDeletion.isEmpty()) {
            Database.delete(sharesForDeletion, false);
        }
    }

    private static List<SObject> getSharesForDeletion(SObjectService sObjectService, Map<Id, User> usersByIds, Map<String, SObject> manualShareByUserIdObjId, String subordinateId, String objId) {
        List<SObject> sharesToDelete = new List<SObject>();
        Id managerId = usersByIds.get(subordinateId).ManagerId;
        if (!usersByIds.containsKey(managerId)) return sharesToDelete;

        if (manualShareByUserIdObjId.containsKey('' + managerId + objId)) {
            sharesToDelete.add(manualShareByUserIdObjId.get('' + managerId + objId));
        }

        if (usersByIds.get(managerId).ManagerId != null) {
            sharesToDelete.addAll(getSharesForDeletion(sObjectService, usersByIds, manualShareByUserIdObjId, managerId, objId));
        }
        return sharesToDelete;
    }

    public static Boolean isSharingPossible(String sObjectApiName) {
        List<CT_Hierarchy_Sharing__mdt> setting = [
                SELECT Id, CT_Active__c, CT_Object_API_Name__c, CT_Record_Type_API_Name__c
                FROM CT_Hierarchy_Sharing__mdt
                WHERE CT_Object_API_Name__c = :sObjectApiName
        ];

        return !setting.isEmpty() && setting[0].CT_Active__c;
    }

   private static Map<String, SObject> getShareByUserIdObjId(List<SObject> shares) {
        Map<String, SObject> shareByUserIdObjId = new Map<String, SObject>();
        for (SObject share : shares) {
            String userId = (String) share.get('UserOrGroupId');
            String objId = (String) share.get('ParentId');
            shareByUserIdObjId.put(userId + objId, share);
        }
        return shareByUserIdObjId;
    }

    private static SObjectService getRelevantClassObject(String sObjectName) {
        if (sObjectName == String.valueOf(Field_Coaching_Report__c.class)) {
            return new FieldCoachingReportService();
        }
        return null;
    }

    public class UserHierarchySelector {
        private Map<Id, UserWrapper> userWrappersByIds = new Map<Id, UserWrapper>();
        private Boolean selectOnlyActiveUsers = false;
        public Map<Id, User> allUsersByIds = new Map<Id, User>();
        public Set<Id> allUsersIds = new Set<Id>();

        public UserHierarchySelector(Set<Id> userIds, Boolean selectOnlyActiveUsers) {
            this.selectOnlyActiveUsers = selectOnlyActiveUsers;
            this.userWrappersByIds = getFullUserHierarchy(userIds);
            System.debug(JSON.serializePretty(userWrappersByIds));
            this.allUsersByIds = getUsersById(this.allUsersIds);
        }

        private Map<Id, UserWrapper> getFullUserHierarchy(Set<Id> userIds) {
            Set<Id> baseSubordinates = new Set<Id>();

            Map<Id, User> usersByIds = getUsersWithSubordinatesById(userIds);
            Set<Id> subordinateIds = new Set<Id>();
            for (User subordinate : usersByIds.values()) {
                if (subordinate.ManagedUsers == null || subordinate.ManagedUsers.isEmpty()) {
                    baseSubordinates.add(subordinate.Id);
                } else {
                    subordinateIds.add(subordinate.Id);
                }
            }
            if (!subordinateIds.isEmpty()) {
                baseSubordinates.addAll(getBaseSubordinates(subordinateIds));
            }

            return getUserHierarchyFromButton(baseSubordinates);
        }

        private Set<Id> getBaseSubordinates(Set<Id> userIds) {
            Map<Id, User> subordinatesByIds = getSubordinatesUsingManagerIdById(userIds);
            Set<Id> baseSubordinateIds = new Set<Id>();

            Set<Id> subordinateIds = new Set<Id>();
            for (User subordinate : subordinatesByIds.values()) {
                if (subordinate.ManagedUsers == null || subordinate.ManagedUsers.isEmpty()) {
                    baseSubordinateIds.add(subordinate.Id);
                } else {
                    subordinateIds.add(subordinate.Id);
                }
            }

            if (!subordinateIds.isEmpty()) {
                baseSubordinateIds.addAll(getBaseSubordinates(subordinateIds));
            }

            return baseSubordinateIds;
        }

        private Map<Id, User> getUsersWithSubordinatesById(Set<Id> userIds) {
            if (this.selectOnlyActiveUsers) {
                return UserProvider.getActiveUsersWithSubordinatesById(userIds);
            }
            return UserProvider.getUsersWithSubordinatesById(userIds);
        }

        private Map<Id, User> getSubordinatesUsingManagerIdById(Set<Id> userIds) {
            if (this.selectOnlyActiveUsers) {
                return UserProvider.getActiveSubordinatesUsingManagerIdById(userIds);
            }
            return UserProvider.getSubordinatesUsingManagerIdById(userIds);
        }

        private Map<Id, UserWrapper> getUserHierarchyFromButton(Set<Id> userIds) {
            Map<Id, User> usersByIds = getUsersById(userIds);
            this.allUsersIds.addAll(usersByIds.keySet());

            Set<Id> managerIds = new Set<Id>();
            Map<Id, UserWrapper> userWrappersByIds = new Map<Id, UserWrapper>();
            for (User user : usersByIds.values()) {
                UserWrapper userWrapper = new UserWrapper();
                userWrapper.userId = user.Id;
                userWrapper.managerId = user.ManagerId;
                userWrapper.subordinatesByIds = new Map<Id, UserWrapper>();

                userWrappersByIds.put(userWrapper.userId, userWrapper);
                managerIds.add(user.ManagerId);
            }
            this.userWrappersByIds = userWrappersByIds;
            this.getAndBuildManagers(managerIds);

            return this.userWrappersByIds;
        }

        private void getAndBuildManagers(Set<Id> managerIds) {
            Map<Id, User> managersByIds = getUsersById(managerIds);

            if (!managersByIds.isEmpty()) {
                this.allUsersIds.addAll(managersByIds.keySet());

                Map<Id, UserWrapper> managerUserWrappersByIds = getManagerUserWrappersByIds(managersByIds);

                if (!managerUserWrappersByIds.isEmpty()) {
                    this.userWrappersByIds = managerUserWrappersByIds;
                }

                Set<Id> nextLevelManagerIds = new Set<Id>();
                for (UserWrapper userWrapper : managerUserWrappersByIds.values()) {
                    nextLevelManagerIds.add(userWrapper.managerId);
                }

                this.getAndBuildManagers(nextLevelManagerIds);
            }
        }

        private Map<Id, User> getUsersById(Set<Id> managerIds) {
            if (this.selectOnlyActiveUsers) {
                return UserProvider.getActiveUsersById(managerIds);
            }
            return UserProvider.getUsersById(managerIds);
        }


        private Map<Id, UserWrapper> getManagerUserWrappersByIds(Map<Id, User> managersByIds) {
            Map<Id, UserWrapper> managerUserWrappersByIds = new Map<Id, UserWrapper>();
            for (UserWrapper subordinateWrapper : userWrappersByIds.values()) {
                if (!managersByIds.containsKey(subordinateWrapper.managerId)) {
                    if (managerUserWrappersByIds.containsKey(subordinateWrapper.userId)) {
                        managerUserWrappersByIds.get(subordinateWrapper.userId).mergeSubordinates(subordinateWrapper.subordinatesByIds);
                    } else {
                        managerUserWrappersByIds.put(subordinateWrapper.userId, subordinateWrapper);
                    }
                } else {
                    if (!managerUserWrappersByIds.containsKey(subordinateWrapper.managerId)) {
                        UserWrapper managerWrapper = new UserWrapper();
                        managerWrapper.userId = subordinateWrapper.managerId;
                        managerWrapper.managerId = managersByIds.get(subordinateWrapper.managerId).ManagerId;
                        managerWrapper.subordinatesByIds = new Map<Id, UserWrapper>();

                        managerUserWrappersByIds.put(managerWrapper.userId, managerWrapper);
                    }
                    managerUserWrappersByIds.get(subordinateWrapper.managerId).mergeSubordinates(
                            new Map<Id, UserWrapper>{
                                    subordinateWrapper.userId => subordinateWrapper
                            });
                }
            }
            return managerUserWrappersByIds;
        }

        public UserWrapper findUserInHierarchy(Id userId) {
            return findUserInSubordinates(this.userWrappersByIds, userId);
        }

        private UserWrapper findUserInSubordinates(Map<Id, UserWrapper> userWrappersByIds, Id userId) {
            UserWrapper result;
            if (userWrappersByIds.containsKey(userId)) {
                return userWrappersByIds.get(userId);
            }
            for (UserWrapper wrapper : userWrappersByIds.values()) {
                result = findUserInSubordinates(wrapper.subordinatesByIds, userId);
                if (result != null) break;
            }

            return result;
        }
    }

    public class UserWrapper {
        private Id userId { get; set; }
        private Id managerId { get; set; }
        private Map<Id, UserWrapper> subordinatesByIds { get; set; }

        public void mergeSubordinates(Map<Id, UserWrapper> newSubordinatesByIds) {
            Map<Id, UserWrapper> result = this.subordinatesByIds;

            for (Id subordinateId : newSubordinatesByIds.keySet()) {
                if (result.containsKey(subordinateId)) {
                    result.get(subordinateId).mergeSubordinates(newSubordinatesByIds.get(subordinateId).subordinatesByIds);
                } else {
                    result.put(subordinateId, newSubordinatesByIds.get(subordinateId));
                }
            }

            this.subordinatesByIds = result;
        }

        public Set<Id> getAllSubordinateIds() {
            Set<Id> subordinateIds = new Set<Id>();

            if (subordinatesByIds.isEmpty()) return subordinateIds;
            for (Id subordinateId : subordinatesByIds.keySet()) {
                subordinateIds.add(subordinateId);
                subordinateIds.addAll(subordinatesByIds.get(subordinateId).getAllSubordinateIds());
            }
            return subordinateIds;
        }
    }

    public abstract class SObjectService {
        public abstract List<SObject> selectSObjectsByOwnerIds(Set<Id> ownerIds);

        public abstract List<SObject> selectManualShares(Set<Id> userIds, Set<Id> sObjectIds);

        public abstract List<SObject> selectOwnerShares(Set<Id> userIds, Set<Id> sObjectIds);

        public abstract SObject createManualShare(Id userId, Id sObjectId, String recordAccess);
    }

    public class FieldCoachingReportService extends SObjectService {
        public override List<SObject> selectSObjectsByOwnerIds(Set<Id> ownerIds) {
            return [
                    SELECT Id , CreatedById , OwnerId
                    FROM Field_Coaching_Report__c
                    WHERE OwnerId IN :ownerIds
            ];
        }

        public override List<SObject> selectManualShares(Set<Id> userIds, Set<Id> sObjectIds) {
            return [
                    SELECT Id, UserOrGroupId, ParentId, RowCause
                    FROM Field_Coaching_Report__Share
                    WHERE RowCause = :MANUAL_SHARE
                    AND ParentId IN :sObjectIds
                    AND UserOrGroupId IN :userIds
            ];
        }

        public override List<SObject> selectOwnerShares(Set<Id> userIds, Set<Id> sObjectIds) {
            return [
                    SELECT Id, UserOrGroupId, ParentId, RowCause
                    FROM Field_Coaching_Report__Share
                    WHERE RowCause = :OWNER_SHARE
                    AND ParentId IN :sObjectIds
                    AND UserOrGroupId IN :userIds
            ];
        }

        public override SObject createManualShare(Id userId, Id sObjectId, String recordAccess) {
            return new Field_Coaching_Report__Share(
                    ParentId = sObjectId,
                    UserOrGroupId = userId,
                    AccessLevel = recordAccess,
                    RowCause = MANUAL_SHARE
            );
        }
    }
}
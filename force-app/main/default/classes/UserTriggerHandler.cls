public with sharing class UserTriggerHandler {

    public static void onBeforeUpdate(List<User> records, Map<Id, User> oldMap) {
        HierarchySharingService.deleteSharingBasedOnUser(records, oldMap);
    }

    public static void onAfterUpdate(List<User> records, Map<Id, User> oldMap) {
        HierarchySharingService.createSharingBasedOnUser(records, oldMap);
        HierarchySharingService.deleteSharingBasedOnDeactivatedUser(records, oldMap);
    }
}
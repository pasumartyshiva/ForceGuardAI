public with sharing class ContactTriggerHandler {

    public static void onBeforeDelete(List<Contact> records) {
        CT_GroupingSharingService.deleteGroupMembers(records);
    }
}
@isTest
private class UserPermissionUtilsTest {

@isTest
    static void testGetUsersToPermission() {
        Test.startTest();
        Map<Id, Boolean> userPermission = UserPermissionUtils.getUsersToPermission(new List<Id> {UserInfo.getUserId()}, 'Sample_Custom_Permission');
        Test.stopTest();
    }
}
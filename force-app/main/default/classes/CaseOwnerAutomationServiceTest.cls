@isTest
private class CaseOwnerAutomationServiceTest {

    @isTest
    private static void testGetOwnersIds() {
        List<Case> cases = new List<Case> {
            new Case (
                OwnerId = UserInfo.getUserId()
            )
        };

        Test.startTest();
        Map<String, List<Id>> ownerIdsMap = CaseOwnerAutomationService.getOwnersIds(cases);
        Test.stopTest();

        System.assertEquals(1, ownerIdsMap.get('Users').size(), 'Users size should be 1');
        System.assertEquals(UserInfo.getUserId(), ownerIdsMap.get('Users').get(0), 'User Id doesn\'t match');
    }
    
    @isTest
    private static void testGetOwners() {
        List<Case> cases = new List<Case> {
            new Case (
                OwnerId = UserInfo.getUserId()
            )
        };

        Test.startTest();
        Map<String, List<Id>> ownerIdsMap = CaseOwnerAutomationService.getOwnersIds(cases);
        Map<Id, SObject> ownersMap = CaseOwnerAutomationService.getOwners(ownerIdsMap.get('Users'));
        Test.stopTest();

        System.assertEquals(1, ownersMap.size(), 'Users size should be 1');
        System.assertEquals(UserInfo.getProfileId(), ((User)ownersMap.get(UserInfo.getUserId())).ProfileId, 'Profile should match.');
    }}
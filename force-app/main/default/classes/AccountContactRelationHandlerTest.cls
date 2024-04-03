/**
 * @date 13.03.2023
 * @see AccountContactRelationHandler
 */
@IsTest
private class AccountContactRelationHandlerTest {
    @TestSetup
    private static void setupTestData() {
        List<User> users = new List<User>{
                TestUtils.prepareUsers(Constants.Profile.NAME_MARKETING, 1)[0],
                TestUtils.prepareUsers(Constants.Profile.NAME_SYSTEM_ADMINISTRATOR, 1)[0]
        };
        insert users;

        prepareData(users[0]);
    }

    @IsTest
    static void shouldDeleteIndirectAcrWhenUserAdmin() {
        //Given
        User adminUser = TestUtils.getUser(
                Constants.Profile.NAME_SYSTEM_ADMINISTRATOR
        );

        //When
        System.runAs(adminUser) {
            delete [SELECT Id FROM AccountContactRelation WHERE IsDirect = FALSE];
        }

        //Then
        Assert.areEqual(
                1,
                [SELECT COUNT() FROM AccountContactRelation],
                'Indirect AccountContactRelation record should has been deleted'
        );
    }

    @IsTest
    static void shouldNotDeleteAcrWhenUserMarketing() {
        //Given
        User marketingUser = TestUtils.getUser(Constants.Profile.NAME_MARKETING);

        //When
        Exception actualEx;
        System.runAs(marketingUser) {
            try {
                delete [SELECT Id FROM AccountContactRelation WHERE IsDirect = FALSE];
            } catch (Exception ex) {
                actualEx = ex;
            }
        }

        //Then
        Assert.areEqual(
                2,
                [SELECT COUNT() FROM AccountContactRelation],
                'Indirect AccountContactRelation record shouldn\'t has been deleted'
        );
        Assert.isTrue(actualEx != null, 'Exception shouldn\'t be empty');
        Assert.isTrue(
                actualEx.getMessage().contains(AccountContactRelationHandler.PERMISSION_ERROR),
                'Exception message should contain custom permission error'
        );
    }

    private static void prepareData(User marketing) {
        List<Account> accounts = TestUtils.prepareAccounts(2);
        insert accounts;

        Contact contact = TestUtils.prepareContacts(accounts[0].Id, 1)[0];
        insert contact;

        insert new AccountShare(
                AccountId = accounts[0].Id,
                UserOrGroupId = marketing.Id,
                RowCause = 'Manual',
                AccountAccessLevel = 'Edit',
                OpportunityAccessLevel = 'Read');

        insert new AccountShare(
                AccountId = accounts[1].Id,
                UserOrGroupId = marketing.Id,
                RowCause = 'Manual',
                AccountAccessLevel = 'Edit',
                OpportunityAccessLevel = 'Read');

        insert new ContactShare(
                ContactId = contact.Id,
                UserOrGroupId = marketing.Id,
                RowCause = 'Manual',
                ContactAccessLevel = 'Edit');

        AccountContactRelation acr = new AccountContactRelation(
                AccountId = accounts[1].Id,
                ContactId = contact.Id
        );
        insert acr;
    }
}
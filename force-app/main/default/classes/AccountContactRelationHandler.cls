/**
 * @date 13.03.2023
 */
public with sharing class AccountContactRelationHandler {

    public static final String PERMISSION_ERROR = 'You are not allowed to delete this record. Please contact Administrator';

    public static void onBeforeDelete(List<AccountContactRelation> acrs) {
        validateProfileOnDeletion(acrs);
    }

    private static void validateProfileOnDeletion(List<AccountContactRelation> acrs) {
        if (!isUserHasAdminProfile(UserInfo.getProfileId())) {
            for (AccountContactRelation acr : acrs) {
                acr.addError(PERMISSION_ERROR);
            }
        }
    }

    private static Boolean isUserHasAdminProfile(Id profileId) {
        return Constants.Profile.NAME_SYSTEM_ADMINISTRATOR == ProfileSelector.byId(profileId).Name;
    }
}
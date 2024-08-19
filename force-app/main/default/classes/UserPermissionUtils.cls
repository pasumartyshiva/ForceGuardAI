/**
 * Utility class for User Permissions.
 */
public class UserPermissionUtils {
    private static final Map<String, Map<Id, Boolean>> resultsCache = new Map<String, Map<Id, Boolean>>(); // cache query results

    /**
     * Method to get a map of user IDs to their permission status.
     *
     * @param usersIds List of user IDs.
     * @param customPermissionDeveloperName Developer name of the custom permission.
     * @return Map of user IDs to their permission status (true if the user has the permission, false otherwise).
     */
    public static Map<Id, Boolean> getUsersToPermission(List<Id> usersIds, String customPermissionDeveloperName) {
        Map<Id, Boolean> userWithPermission = new Map<Id, Boolean>();
        List<Id> userIdsToQueryFor = new List<Id>();
        if (!resultsCache.containsKey(customPermissionDeveloperName)) {
            resultsCache.put(customPermissionDeveloperName, new Map<Id, Boolean>());
        }
        for (Id userId : usersIds) {
            if (resultsCache.get(customPermissionDeveloperName).containsKey(userId)) {
                userWithPermission.put(userId, resultsCache.get(customPermissionDeveloperName).get(userId));
            } else {
                userIdsToQueryFor.add(userId);
            }
        }

        if (!userIdsToQueryFor.isEmpty()) {
            Map<Id, Boolean> queryResults = queryForResults(userIdsToQueryFor, customPermissionDeveloperName);
            userWithPermission.putAll(queryResults);
            resultsCache.get(customPermissionDeveloperName).putAll(queryResults);
        }

        return userWithPermission;
    }

    private static Map<Id, Boolean> queryForResults(List<Id> usersIds, String customPermissionDeveloperName) {
        List<Id> permissionSetsAndProfilesWithPerm = getPsAndProfileswithCustomPerm(customPermissionDeveloperName);

        // Get all permission set assignments for the given user IDs
        List<PermissionSetAssignment> psas = [SELECT AssigneeId, PermissionSetId FROM PermissionSetAssignment WHERE AssigneeId IN :usersIds];
        System.debug(psas);
        Map<Id, List<Id>> permissionSetByUserId = new Map<Id, List<Id>>();
        for (PermissionSetAssignment psa : psas) {
            if (permissionSetByUserId.containsKey(psa.AssigneeId)) {
                permissionSetByUserId.get(psa.AssigneeId).add(psa.PermissionSetId);
            } else {
                permissionSetByUserId.put(psa.AssigneeId, new List<Id>{psa.PermissionSetId});
            }
        }

        // Get all users and their profile IDs
        List<User> users = [SELECT ProfileId FROM User WHERE Id IN :usersIds];
        Map<Id, Id> profileByUserId = new Map<Id, Id>();
        for (User u : users) {
            profileByUserId.put(u.Id, u.ProfileId);
        }

        Map<Id, Boolean> userWithPermission = new Map<Id, Boolean>();

        // Check if each user has the permission
        for (Id userId : usersIds) {
            userWithPermission.put(userId,
                permissionSetsAndProfilesWithPerm.contains(profileByUserId.get(userId)) ||
                    listHasAny(permissionSetsAndProfilesWithPerm, permissionSetByUserId.get(userId))
            );
        }

        return userWithPermission;
    }

    /**
     * Method to get a list of IDs of permission sets and profiles with a given custom permission.
     *
     * @param customPermissionDeveloperName Developer name of the custom permission.
     * @return List of IDs of permission sets and profiles with the custom permission.
     */
    private static List<Id> getPsAndProfileswithCustomPerm(String customPermissionDeveloperName) {
        List<SetupEntityAccess> seas = [
            SELECT ParentId
            FROM SetupEntityAccess 
            WHERE 
                SetupEntityId IN (
                    SELECT Id 
                    FROM CustomPermission 
                    WHERE DeveloperName = :customPermissionDeveloperName
                ) AND
                SetupEntityType = 'CustomPermission'
        ];
        List<Id> result = new List<Id>();
        for (SetupEntityAccess sea : seas) {
            result.add(sea.ParentId);
        }

        return result;
    }

    /**
     * Method to check if any ID from the first list is present in the second list.
     *
     * @param l1 First list of IDs.
     * @param l2 Second list of IDs.
     * @return true if any ID from the first list is present in the second list, false otherwise.
     */
    private static Boolean listHasAny(List<Id> l1, List<Id> l2) {
        for (Id i1 : l1) {
            if (l2?.contains(i1) ?? false) {
                return true;
            }
        }
        return false;
    }
    
}
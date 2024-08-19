/**
 * Service class for Case Owner Automation.
 */
public class CaseOwnerAutomationService {
    private static final Map<Id, SObject> queryCache = new Map<Id, SObject>();
    
    /**
     * Method to get a map of owner types to their IDs.
     *
     * @param cases List of Case records.
     * @return Map of owner types ('Users' or 'Queues') to their IDs.
     */
    public static Map<String, List<Id>> getOwnersIds(List<Case> cases) {
        Map<String, List<Id>> ownerIdsMap = new Map<String, List<Id>>();
        ownerIdsMap.put('Users', new List<Id>());
        ownerIdsMap.put('Queues', new List<Id>());
        
        for (Case currentCase : cases) {
            Boolean ownerIsAUser = isUserId(currentCase.OwnerId);
            if (ownerIsAUser) {
                ownerIdsMap.get('Users').add(currentCase.OwnerId);
            } else {
                ownerIdsMap.get('Queues').add(currentCase.OwnerId);
            }
        }

        return ownerIdsMap;
    }

    /**
     * Method to get a map of owner IDs to their records.
     *
     * @param ownersIds List of owner IDs.
     * @return Map of owner IDs to their records (User or Group).
     */
    public static Map<Id, SObject> getOwners(List<Id> ownersIds) {
        Map<Id, SObject> ownersMap = new Map<Id, SObject>();
        List<Id> userIdsToQuery = new List<Id>();
        List<Id> queueIdsToQuery = new List<Id>();
        
        for (Id ownerId : ownersIds) {
            if (queryCache.containsKey(ownerId)) {
                ownersMap.put(ownerId, queryCache.get(ownerId));
            } else if (isUserId(ownerId)) {
                userIdsToQuery.add(ownerId);
            } else {
                queueIdsToQuery.add(ownerId);
            }
        }

        // Get users by their IDs
        if (!userIdsToQuery.isEmpty()) {
            Map<Id, User> users = new Map<Id, User>([SELECT Id, ProfileId FROM User WHERE Id IN :userIdsToQuery]);
            ownersMap.putAll(users);
            queryCache.putAll(users);
        }

        // Get queues by their IDs
        if (!queueIdsToQuery.isEmpty()) {
            Map<Id, Group> queues = new Map<Id, Group>([SELECT Id, Name FROM Group WHERE Type = 'Queue' AND Id IN :queueIdsToQuery]);
            ownersMap.putAll(queues);
            queryCache.putAll(queues);
        }
        
        return ownersMap;        
    }

    /**
     * Method to check if a given ID is a User ID.
     *
     * @param sId ID to check.
     * @return true if the ID is a User ID, false otherwise.
     */
    public static Boolean isUserId(Id sId) {
        return ((String)(sId ?? '')).startsWith('005');
    }
    
}
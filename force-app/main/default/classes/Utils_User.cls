public with sharing class Utils_User {
    
    public static List<User> getPublicUsers(){
        // Retrieve the list of users in the public group
        List<User> usersInGroup = [
            SELECT Id 
            FROM User 
            WHERE Id IN (SELECT UserOrGroupId FROM GroupMember WHERE Group.DeveloperName = 'Integration_Users')
        ];

        return usersInGroup;
    }

    public static Set<Id> getPublicUserIds(){
        // Retrieve the list of users in the public group
        List<User> usersInGroup = getPublicUsers();

        // Set to store the Ids of users in the public group
        Set<Id> usersInGroupIds = new Set<Id>();
        for(User userRecord : usersInGroup) {
            usersInGroupIds.add(userRecord.Id);
        }

        return usersInGroupIds;
    }
}
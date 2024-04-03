/**
 * @date 14.03.2023
 */
public with sharing class ProfileSelector {

    public static Profile byName(String name) {
        return [
                SELECT Id
                FROM Profile
                WHERE Name = :name
        ];
    }

    public static Profile byId(Id profileId) {
        return [
                SELECT
                        Name
                FROM Profile
                WHERE Id = :profileId
        ];
    }
}
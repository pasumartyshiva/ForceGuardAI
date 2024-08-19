/**
 * BrightreeEventsCreatorContext class is a context class that utilizes a strategy pattern
 * to prepare and send Salesforce event records based on incoming SObject records.
 */
public class BrightreeEventsCreatorContext {

    private IBrightreeEventsCreator strategy;

    /**
     * setStrategy method sets the strategy for event preparation.
     * 
     * @param strategy The strategy to be set for event preparation.
     */
    public void setStrategy(IBrightreeEventsCreator strategy) {
        this.strategy = strategy;
    }

    /**
     * sendEvents method sends events based on incoming SObject records using the specified strategy.
     * 
     * @param records List of SObject records for which events need to be sent.
     * @return List of Database.SaveResult indicating the results of event publication.
     */
    public List<Database.SaveResult> sendEvents(List<SObject> records) {

        String strategyClassName = String.valueOf(strategy).split(':')[0];
        try {
            List<SalesforceUpdates__e> publishingEvents = strategy.prepareEvents(recordsNotModifiedByIntegrationUser(records));
            if (publishingEvents.size() == 0) {
                return null;
            }

            List<Database.SaveResult> results = new List<Database.SaveResult>();
            for (SalesforceUpdates__e event : publishingEvents) {
                results.add(EventBus.publish(event));
            }
            ErrorLogger.logError('Events','Events' , 'BrightreeEventsCreatorContext:' + strategyClassName, 'sendEvents' , 'Events result: ' + JSON.serialize(results), JSON.serialize(publishingEvents), null, null);
            return results;
        } catch (Exception e) {
            ErrorLogger.logError('Exception','Events' , 'BrightreeEventsCreatorContext:' + strategyClassName, 'sendEvents' , 'Events Failed to Send', null, e, null);
            return null;
        }
    }

    /**
     * recordsNotModifiedByIntegrationUser method filters out records modified by integration users.
     * 
     * @param newRecords List of SObject records to filter.
     * @return List of SObject records not modified by integration users.
     */
    private List<SObject> recordsNotModifiedByIntegrationUser(List<SObject> newRecords) {
        // Check if any record's LastModifiedById matches a user in the public group
        List<SObject> listSObjects = new List<SObject>();
        for(SObject objSr : newRecords) {
            if(!integrationUserIds.contains((Id)objSr.get('LastModifiedById'))) {
                listSObjects.add(objSr);
            }
        }

        return listSObjects;
    }

    private static final Set<Id> integrationUserIds {
        get {
            if (integrationUserIds == null) {
                Group publicGroup = [SELECT Id FROM Group WHERE DeveloperName = 'Integration_Users' LIMIT 1];
                List<User> usersInGroup = [SELECT Id FROM User WHERE Id IN (SELECT UserOrGroupId FROM GroupMember WHERE GroupId = :publicGroup.Id)];

                integrationUserIds = new Set<Id>();
                for(User u : usersInGroup) {
                    integrationUserIds.add(u.Id);
                }
            }
            return integrationUserIds;
        } private set;
    }
}
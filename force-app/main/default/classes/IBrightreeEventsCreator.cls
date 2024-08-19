public interface IBrightreeEventsCreator {
    
    List<SalesforceUpdates__e> prepareEvents(List<SOBject> records);

}
global class UpdateAccountBatch implements Database.Batchable<sObject> {
    global Database.QueryLocator start(Database.BatchableContext bc) {
        // Query all Account records
        String query = 'SELECT Id FROM Account';
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<Account> scope) {
       Database.update(scope);
    }
    
    global void finish(Database.BatchableContext bc) {
        // Execute any post-processing logic here
    }
}
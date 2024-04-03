global class scriptbatch implements Database.Batchable<SObject> {

    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'select OwnerId , id from Field_Coaching_Report__c where OwnerId in (select id from user where IsActive = false and manager.IsActive = true)'; 
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Field_Coaching_Report__c> scope) {
        set<Id> allUsers = new set<Id>();
        for(Field_Coaching_Report__c userId : scope){
            allUsers.add(userId.OwnerId);
        }
        List<Field_Coaching_Report__c> recordsToUpdate = new List<Field_Coaching_Report__c>();
        Map<Id,User> mapOfUsers = new Map<Id,User>([select id , ManagerId from user where ID IN :allUsers]);
        
        for (Field_Coaching_Report__c record : scope) {
           record.OwnerId = mapOfUsers.get(record.OwnerId).ManagerId;
           recordsToUpdate.add(record);
        }

        // Update the modified records
        if (!recordsToUpdate.isEmpty()) {
            system.debug('s'+recordsToUpdate);
            Database.update(recordsToUpdate,false);
        }
    }

    global void finish(Database.BatchableContext BC) {
        // Optionally, you can perform any post-processing or logging here
    }
}
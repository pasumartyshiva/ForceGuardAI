global class PauseQueueOrderUpdate implements Database.Batchable<SObject>,Schedulable{
    // Batchable interface methods
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id,Status,Time_in_Pause_Queue__c,Service_Type__c,Dispensing_Decision__c,SpecificReasonforDenial__c,
                Order_Pause_Notes__c,DateTime_entering_Pause_Queue__c
            FROM Case
            WHERE RecordType.DeveloperName = 'Order'
            AND Service_Type__c = 'LifeVest'
            AND DateTime_leaving_Pause_Queue__c = NULL
            AND DateTime_entering_Pause_Queue__c != NULL
            AND Dispensing_Decision__c != 'Dispensing Denied'
            AND Dispensing_Decision__c != 'Deny - Intake Team Action Required'
        ]);
    }
    
    global void execute(Database.BatchableContext bc, List<Case> orders) {
        try{
            List<Case> ordersToUpdate = new List<Case>();
            BusinessHours businessHoursId = [SELECT Id FROM BusinessHours WHERE IsActive = true AND Name = 'EST Business Hours'];
            Datetime currentTime= System.now();
            for (Case order : orders) {
                Datetime enteringTime = order.DateTime_entering_Pause_Queue__c ;
                Decimal diffHours = BusinessHours.diff(businessHoursId.Id, enteringTime,currentTime);
                Decimal timeInPauseQueue = diffHours/3600000;
                if(timeInPauseQueue > 6) {
                    order.Dispensing_Decision__c = 'Dispensing Denied';
                    order.SpecificReasonforDenial__c = 'MO Rcvd with no supporting documentation';
                    order.Order_Pause_Notes__c = order.Order_Pause_Notes__c != null ? order.Order_Pause_Notes__c + '\n' : '';
                    order.Order_Pause_Notes__c += 'No Medical Records received within 6 hours of MO received';
                    order.Status = 'Dispensing';
                    ordersToUpdate.add(order);
                }
            }
            if(ordersToUpdate.size()>0){
                update ordersToUpdate;
            }
        }catch(Exception ex){
            System.debug('Error'+ex);
        }
    }
    
    global void finish(Database.BatchableContext bc) {
        // Optional: Add any cleanup or finalization logic here
    }
    
    // Schedulable interface method
    
    global void execute(SchedulableContext sc) {
        PauseQueueOrderUpdate u= new PauseQueueOrderUpdate();
        Database.executeBatch(u);
        // Schedule the batch job to run
        /*System.schedule('PauseQueueOrder1', '0 0 * * * ?', new PauseQueueOrderUpdate());
        System.schedule('PauseQueueOrder2', '0 10 * * * ?', new PauseQueueOrderUpdate());
        System.schedule('PauseQueueOrder3', '0 20 * * * ?', new PauseQueueOrderUpdate());
        System.schedule('PauseQueueOrder4', '0 30 * * * ?', new PauseQueueOrderUpdate());
        System.schedule('PauseQueueOrder5', '0 40 * * * ?', new PauseQueueOrderUpdate());
        System.schedule('PauseQueueOrder6', '0 50 * * * ?', new PauseQueueOrderUpdate());*/
    }
}
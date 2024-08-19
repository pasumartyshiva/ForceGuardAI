/*
*********************************************************
Apex Class Name    : UpdateOrderPriority
Created Date       : May 15, 2024
@description       : This Batch Apex updates the Order_Priority__c field on Case Object on the basis of PriorityScore__c where 0 is the highest priority
                     and is scheduled to run in every 5 minutes.
@author            : Rakshit Kumar
*/

public class UpdateOrderPriority implements Database.batchable<sObject>,Schedulable {
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        Id lvDispensingQueueId = [Select Id from group where type='queue' and developername = 'LV_Dispensing_Queue']?.Id;
        Id cdxDispensingQueueId = [Select Id from group where type='queue' and developername = 'CDx_Dispensing_Queue']?.Id;
        String query = 'Select Id,Order_Priority__c,PriorityScore__c  from Case';
        String whereCondition = ' Where Status In(\''+ 'New' +'\',\''+ 'Dispensing' +'\') And RecordType.Name =  \''+ 'Order' +'\' And ownerId In(:lvDispensingQueueId,:cdxDispensingQueueId)';
        String orderBy = ' Order By PriorityScore__c Desc';
        String limitFilter = ' Limit 200';
        String finalQuery = query + whereCondition + orderBy + limitFilter;
        return Database.getQueryLocator(finalQuery);
    }
    public void execute(Database.BatchableContext bc, List<Case> orderList){
        Integer priority = 0;
        Order_Priority__c   customSetting = Order_Priority__c.getOrgDefaults();
        Integer priorityScore = Integer.ValueOf(customSetting.Priority_Score__c);
        if(Integer.ValueOf(orderList[0].PriorityScore__c) > priorityScore){
            customSetting.Priority_Score__c = orderList[0].PriorityScore__c;
            update customSetting;
        }
        for(Case order : orderList){
            order.Order_Priority__c = String.valueOf(priority);
            priority++;
        }
        try{
            Database.SaveResult[] results = Database.update(orderList, false);
        }catch(Exception ex){
            System.debug('Error'+ex);
        }
    }
    public void finish(Database.BatchableContext bc){
        
    }
    
    public void execute(SchedulableContext sc) {
        UpdateOrderPriority u = new UpdateOrderPriority();
        Database.ExecuteBatch(u);
    }
}
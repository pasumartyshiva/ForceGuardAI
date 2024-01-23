/*
*********************************************************
Apex Class Name    : UpdateServiceResourceStatus
Created Date       : January 18, 2024
@description       : This Scheduler class runs daily in the middle of the night to update the status of service resources.
@author            : Rakshit Kumar
*/
public with sharing class UpdateServiceResourceStatus implements Schedulable {
    public void execute(SchedulableContext sc) {
      Database.executeBatch(new UpdateServiceResourcesStatusToActive());
      Database.executeBatch(new UpdateServiceResourcesStatusToPending());  
   }

}
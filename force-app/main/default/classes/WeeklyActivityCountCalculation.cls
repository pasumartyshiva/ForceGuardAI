/*
*********************************************************
Apex Class Name    : WeeklyActivityCountCalculation
Created Date       : March 08, 2024
@description       : This Batch Apex will calculate the weekly activity count for the Service Resource 
@author            : Somesh Mahapatra
*/
public class WeeklyActivityCountCalculation implements Database.Batchable<sObject> {
 public Database.QueryLocator start(Database.BatchableContext bc){
      
     string SRStatus='Active';
     String query = 'Select Id,Weekly_Activity_Count__c from ServiceResource where  Status__c=:SRStatus';
	 return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext bc, List<ServiceResource> activeSRs) 
    {
        WeeklyActivityCalculationImplement calculateActivity= new WeeklyActivityCalculationImplement();
        calculateActivity.WeeklyActivityCalulationOperation(activeSRs);
    }
    public void finish(Database.BatchableContext bc){

       
    }
}
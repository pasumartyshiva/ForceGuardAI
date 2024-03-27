/*
*********************************************************
Apex Class Name    : AlertPatientAgreementNotReceived
Created Date       : March 19, 2024
@description       : This schedulable Apex updates the jeopardy reason of Work Order to 'PA Not Received' when no PA is Received 
                     within 24 hrs and create service adjustments. 
@author            : Somesh Mahapatra
*/
public class AlertPatientAgreementNotReceived  implements Database.Batchable<sObject> {
    public static final String WORKORDERSTATUS = 'In Progress';
    public static final String WORKORDERTYPE = 'Fitting';  
    public static final List<String> WORKORDERSTATUSES = new List<String>{'In Progress','Patient Agreement Received'};
    public Database.QueryLocator start(Database.BatchableContext bc)
      {
        DateTime hourAgoTime = System.now().addMinutes(-60);
        String query = 'select In_Jeopardy__c,In_Jeopardy_Reason__c,Fee_for_Service__c,Status,Assigned_Resource__c,Fitting_Completed_Date_Time__c'
            +',(select id,FSL__InJeopardy__c,FSL__InJeopardyReason__c from ServiceAppointments)'+
            ',(select id,Work_Order__c,Deduction_Type__c from Service_Adjustments__r)'+
            'from WorkOrder where WorkTypeId in (select Id from WorkType where Name=:WORKORDERTYPE) and Status in:WORKORDERSTATUSES' ;
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext bc, List<WorkOrder> WorkOrderList) 
    {
        List<WorkOrder> WOtoUpdate= New List<WorkOrder>();
        List<ServiceAppointment> SAtoUpdate= New List<ServiceAppointment>();
        List<Service_Adjustment__c> serviceAdjustmentToCreate = New List<Service_Adjustment__c>();
        list<RecordType> recordType= [Select ID from RecordType where DeveloperName='PSR_Deduction' and SobjectType='Service_Adjustment__c'];
        for(WorkOrder WO: WorkOrderList)
        {
            boolean creat72hrsSA=true;
            List<ServiceAppointment> SAList= WO.ServiceAppointments;
             if(WO.Status=='Patient Agreement Received' && WO.In_Jeopardy__c==true && WO.In_Jeopardy_Reason__c=='PA Not Received')
                {
                    WO.In_Jeopardy__c=false;
                    WO.In_Jeopardy_Reason__c=null;
                    WOtoUpdate.add(WO);
                    For(ServiceAppointment SA:SAList)
                    {
                        SA.FSL__InJeopardy__c=false;
                        SA.FSL__InJeopardyReason__c=null;
                        SAtoUpdate.add(SA);
                    }
                }
            
             Else If(WO.Status=='In Progress')
                {
                 if(WO.Fitting_Completed_Date_Time__c!=null)
                 {
                     list<Service_Adjustment__c> serviceAdjustmentList= WO.Service_Adjustments__r; 
                       for(Service_Adjustment__c serviceAdjust:serviceAdjustmentList )
                       {
                           if(serviceAdjust.Work_Order__c==WO.id && serviceAdjust.Deduction_Type__c=='PA received greater than 72 hours after fitting was complete')
                           {
                               creat72hrsSA=false;
                               break;
                           }
                           
                       }
                     
                     if((System.datetime.now().getTime()-WO.Fitting_Completed_Date_Time__c.getTime() )/3600000>24 && WO.In_Jeopardy_Reason__c!='PA Not Received' )
          			  {
            		    WO.In_Jeopardy__c=True;
             		    WO.In_Jeopardy_Reason__c='PA Not Received';
		                WOtoUpdate.add(WO);
                          
                          For(ServiceAppointment SA:SAList)
                   			 { 
                                SA.FSL__InJeopardy__c=True;
                                SA.FSL__InJeopardyReason__c='PA Not Received';
                                SAtoUpdate.add(SA);
                    		 }
                
               			Service_Adjustment__c SA= new Service_Adjustment__c();
                        SA.Amount__c=-50;
                        SA.Notes__c='PA received over 24 hours';
                        SA.Status__c='Approved for Payment';
                        SA.Type_of_Adjustment__c='Deduction';
                        SA.Deduction_Type__c='PA received greater than 24 hours after fitting was complete';
                        SA.Work_Order__c=WO.id;
                        SA.Service_Resource__c=WO.Assigned_Resource__c;
                        SA.Date_of_Service__c=Date.Today();
                        SA.RecordTypeId=recordType[0].Id;
                        
                        serviceAdjustmentToCreate.add(SA);
                        }
                     Else if((System.datetime.now().getTime()-WO.Fitting_Completed_Date_Time__c.getTime() )/3600000>72 && creat72hrsSA)
                        {
                        Service_Adjustment__c SA= new Service_Adjustment__c();
                        SA.Amount__c=-WO.Fee_for_Service__c+50;
                        SA.Notes__c='PA received over 72 hours';
                        SA.Status__c='Approved for Payment';
                        SA.Type_of_Adjustment__c='Deduction';
                        SA.Deduction_Type__c='PA received greater than 72 hours after fitting was complete';
                        SA.Work_Order__c=WO.id;
                        SA.Service_Resource__c=WO.Assigned_Resource__c;
                        SA.Date_of_Service__c=Date.Today();
                        SA.RecordTypeId=recordType[0].Id;
                        
                        serviceAdjustmentToCreate.add(SA);
                  
                        }  
                 }
           }
        }
        if(WOtoUpdate.size()>0)
        {
            Try
            {
                update WOtoUpdate;
            }
            catch(Exception ex)
            {
                system.debug(ex.getMessage());
             }
        }
        if(serviceAdjustmentToCreate.size()>0)
        {
            try
           		 {
              		Insert serviceAdjustmentToCreate;	
            		}
            catch(Exception ex)
            	{
                system.debug(ex.getMessage());
              	 }
        }
         if(SAtoUpdate.size()>0)
        {
            try
            {
        	update SAtoUpdate;
            }
            catch(Exception ex)
            {
            system.debug(ex.getMessage());
            }
        }
    }
    
    public void finish(Database.BatchableContext bc){
        System.scheduleBatch(new AlertPatientAgreementNotReceived(), 'PatientAgreementNotReceivedJeopardy', 60);
        System.debug('Batch executed successfully');
    }

}
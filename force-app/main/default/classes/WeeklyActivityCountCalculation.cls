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
         //'SELECT ID,AppointmentNumber,Assigned_Resource__c,Status,SchedStartTime, TYPEOF ParentRecord WHEN WorkOrder THEN Id,Tax,Fee_for_Service__c,Assigned_Resource__c,WorkType.Name,WorkType.Base_Activity_Count__c,WorkType.Base_Fee__c,WorkType.Base_Fee_Range__c,WorkType.Include_in_Weekly_Activity_Count__c END FROM ServiceAppointment WHERE SchedStartTime>:firstDayOfWeek and SchedStartTime<:lastDayOfWeek ' ;
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext bc, List<ServiceResource> activeSRs) 
    {
        date todaydate = date.today();
        integer dayNum=Math.mod(Date.newInstance(1900, 1, 7).daysBetween(todaydate),7);
        date lastDayOfWeek= todaydate+(7-(dayNum));
        date firstDayOfWeek= todaydate-(dayNum);
        //if(dayNum==0){
                //firstDayOfWeek=todaydate;
                //lastDayOfWeek=todaydate+7;
        //}else{
            //  firstDayOfWeek=todaydate-(dayNum);
            //  lastDayOfWeek=todaydate+(7-(dayNum));
        //}
        //list<ServiceResource> activeSRs=[Select Id,Weekly_Activity_Count__c from ServiceResource where    Status__c='Active'];
        //
        List<ServiceAppointment> serviceAppointmentList=[SELECT ID,AppointmentNumber,Assigned_Resource__c,Status,SchedStartTime, TYPEOF ParentRecord WHEN WorkOrder THEN Id,Fee_for_Service__c,Assigned_Resource__c,WorkType.Name,WorkType.Base_Activity_Count__c,WorkType.Base_Fee__c,WorkType.Base_Fee_Range__c,WorkType.Include_in_Weekly_Activity_Count__c,WorkType.Base_Fee_Sunday__c END FROM ServiceAppointment WHERE SchedStartTime>:firstDayOfWeek and SchedStartTime<:lastDayOfWeek and Assigned_Resource__c in:activeSRs ];
        //list<WorkOrder> WorkordertoUpdate= New list<WorkOrder>();
        Map<Id, decimal> assignResWOMap=new Map<Id, decimal>();
        for (ServiceResource Sr: activeSRs)
        {
           assignResWOMap.put(Sr.Id,0); 
        }
        for (ServiceAppointment SA :serviceAppointmentList)
        { 
            decimal activityCount=0;
            WorkOrder wo = SA.ParentRecord;
            if(wo.WorkType.Include_in_Weekly_Activity_Count__c)
            {
                if(wo.Fee_for_Service__c>0)
                {
               integer day=Math.mod(Date.newInstance(1900, 1, 7).daysBetween(SA.SchedStartTime.date()),7);
               activityCount= calculateActivities(wo.Fee_for_Service__c,wo.WorkType.Name,wo.WorkType.Base_Activity_Count__c,wo.WorkType.Base_Fee_Sunday__c,wo.WorkType.Base_Fee_Range__c,day);
                }//wo.Tax=activityCount;
               //WorkordertoUpdate.add(wo);
            }
            if(!assignResWOMap.containsKey(SA.Assigned_Resource__c))
                {
                    assignResWOMap.put(SA.Assigned_Resource__c,activityCount);
                }
                else
                {
                    //decimal actualCount= assignResWOMap.get(wo.Assigned_Resource__c)+ activityCount;
                   assignResWOMap.put(SA.Assigned_Resource__c, assignResWOMap.get(SA.Assigned_Resource__c)+ activityCount);
                }
        }
        list<ServiceResource> srToUpdate=new list<ServiceResource>();
        for (ServiceResource Sr: activeSRs)
        {
         if(assignResWOMap.containsKey(Sr.Id))
         {
             if(Sr.Weekly_Activity_Count__c!=assignResWOMap.get(Sr.Id))
             {
             Sr.Weekly_Activity_Count__c=assignResWOMap.get(Sr.Id);
                 srToUpdate.add(Sr);
             }
         }
            else
            {
                if(Sr.Weekly_Activity_Count__c!=0)
                {
               Sr.Weekly_Activity_Count__c=0;
                    srToUpdate.add(Sr);
                }
            } 
        }
       //update WorkordertoUpdate;
          update srToUpdate;
    }
    private static Decimal calculateActivities(Decimal serviceFee,String typeOfService, Decimal baseCount,Decimal baseFeeSunday, Decimal baseFeeRange , integer isSunday)
    {
        Decimal countActivity=0;
       
        if (typeOfService == 'Document Collection') {
            if(serviceFee<=baseFeeRange)
                 {
                 countActivity=baseCount;   
                }
             else if (serviceFee < 185) {
                countActivity = baseCount*2;
            } else {
                countActivity = baseCount*2 + Math.ceil((serviceFee - 184.99) / 150);
            }
            
        } else if (typeOfService == 'Equipment Retrieval') {
            if(serviceFee<baseFeeRange)
        {
          countActivity=baseCount;   
        }
            else if (serviceFee < 126) {
                countActivity = baseCount*2;
            } else {
                countActivity = 2;
            }
        } else if (typeOfService == 'In-service') {
            if(serviceFee<=baseFeeRange)
        {
          countActivity=baseCount;   
        } 
            else if (serviceFee < 165) {
                countActivity = baseCount*2;
            } else {
                countActivity = 2;
            }
        } else if (typeOfService == 'Fitting' || typeOfService == 'Attempt to Fit' || typeOfService == 'Refit'||typeOfService == 'SNF/POD' ||typeOfService =='PSR Training') {
           if(serviceFee<baseFeeRange)
        {
          countActivity=baseCount;   
        }
         else   {
                countActivity = baseCount + Math.ceil((serviceFee - (baseFeeRange-0.01)) / 150);
            }
            
        } else if ( typeOfService == 'Follow-up' || typeOfService == 'Attempt to Follow-Up') {
            
            if (isSunday==0) {
                 if(serviceFee<=baseFeeSunday)
                 {
                    countActivity=baseCount;   
                 }
                else
                {
                countActivity = baseCount + Math.ceil((serviceFee - baseFeeSunday) / 150);
                }
               
            } else {
                  if(serviceFee<=baseFeeRange)
                 {
                    countActivity=baseCount;   
                 }
                else
                {
                countActivity = baseCount + Math.ceil((serviceFee - baseFeeRange) / 150);
                 }
            }
        } 
        

        return countActivity;
    }
    public void finish(Database.BatchableContext bc){
       
    }
}
public class FollowUpWorkOrderNoActivityCheck implements schedulable {
   
    DateTime hourAgo = System.now().addMinutes(-60);
    DateTime hourAgoCritical = System.now().addMinutes(-75);
    DateTime twohourAgo = System.now().addMinutes(-120);
    DateTime twohourAgoUrgent = System.now().addMinutes(-135);
    DateTime threehourAgo = System.now().addMinutes(-180);
    DateTime threehourAgoNormal = System.now().addMinutes(-195);
     
    public void execute(SchedulableContext SC) 
    {
        
        List<WorkOrder> WOs= [select id,Priority,In_Jeopardy__c,In_Jeopardy_Reason__c,Status,CreatedDate,WorkTypeId from WorkOrder where WorkTypeId in (select Id from WorkType where Name='Follow-Up') and Status='New' and CreatedDate<=:hourAgo];
        list<Id> workOrders= new List<Id>();
        list<Id> workOrdersCritial= new List<Id>();
        list<Id> workOrdersUrgent= new List<Id>(); 
        list<Id> workOrdersNormal= new List<Id>();
        if(WOs!=null)
        {
        for (WorkOrder WO : WOs) {
              
            
            if(WO.Priority=='Critical' && WO.CreatedDate <= hourAgo)
            {
                workOrdersCritial.add(WO.Id);
                workOrders.add(WO.Id);
            }
             else if(WO.Priority=='Urgent' && WO.CreatedDate <= twohourAgo)
            {
                workOrdersUrgent.add(WO.Id);
                workOrders.add(WO.Id);
            }
            else if(WO.Priority=='Normal' && WO.CreatedDate <= threehourAgo)
            {
                workOrdersNormal.add(WO.Id);
                workOrders.add(WO.Id);
            }
            
        }
       
        list<ServiceAppointment> SAs= [SELECT id,ParentRecordId from ServiceAppointment WHERE ParentRecordId IN :workOrders and Status in ('Scheduled', 'Dispatched','Confirmed','On-Site','Completed')];
      for(ServiceAppointment SA: SAs)
      {
          if(WorkOrdersCritial.Contains(SA.ParentRecordId)){
              integer ind= WorkOrdersCritial.indexOf(SA.ParentRecordId);
              WorkOrdersCritial.Remove(ind);
          }          
         else if(workOrdersUrgent.Contains(SA.ParentRecordId)){
              integer ind= workOrdersUrgent.indexOf(SA.ParentRecordId);
              workOrdersUrgent.Remove(ind);
          } 
         else if(workOrdersNormal.Contains(SA.ParentRecordId)){
              integer ind= workOrdersNormal.indexOf(SA.ParentRecordId);
              workOrdersNormal.Remove(ind);
          } 
      }
            //Check for Critical//
            if(workOrdersCritial.size()>0)
            {
        List<Service_Resource_Conversation__c> broadCasts= [select ID,Work_Order__c from Service_Resource_Conversation__c where Work_Order__c in :WorkOrdersCritial and CreatedDate >=:hourAgoCritical];
        
        for(Service_Resource_Conversation__c broadCast: broadCasts)
        {
              if(WorkOrdersCritial.Contains(broadCast.Work_Order__c))
              {
              integer ind= WorkOrdersCritial.indexOf(broadCast.Work_Order__c);
                  WorkOrdersCritial.Remove(ind);
              }            
        }
        
        list<Note> notes= [select ID, ParentId from Note where ParentId in :WorkOrdersCritial and CreatedDate >=:hourAgoCritical];
        for(Note note: notes)
        {
              if(WorkOrdersCritial.Contains(note.ParentId)){
              integer ind= WorkOrdersCritial.indexOf(note.ParentId);
              WorkOrdersCritial.Remove(ind);
          }             
        }
        List<FeedItem> feeds=[SELECT ParentId FROM FeedItem WHERE ParentId in : WorkOrdersCritial and CreatedDate >=:hourAgoCritical];
         for(FeedItem feed: feeds)
        {
              if(WorkOrdersCritial.Contains(feed.ParentId)){
              integer ind= WorkOrdersCritial.indexOf(feed.ParentId);
              WorkOrdersCritial.Remove(ind);
          }             
        }
            }
      //Check For Urgent//
        if(workOrdersUrgent.size()>0)
        {
         List<Service_Resource_Conversation__c> broadCastsUrgent= [select ID,Work_Order__c from Service_Resource_Conversation__c where Work_Order__c in :workOrdersUrgent and CreatedDate >=:twohourAgoUrgent];
        
        for(Service_Resource_Conversation__c broadCast: broadCastsUrgent)
        {
              if(workOrdersUrgent.Contains(broadCast.Work_Order__c)){
              integer ind= workOrdersUrgent.indexOf(broadCast.Work_Order__c);
              workOrdersUrgent.Remove(ind);
          }             
        }
        
        list<Note> notesUrgent= [select ID, ParentId from Note where ParentId in :workOrdersUrgent and CreatedDate >=:twohourAgoUrgent];
        for(Note note: notesUrgent)
        {
              if(workOrdersUrgent.Contains(note.ParentId)){
              integer ind= workOrdersUrgent.indexOf(note.ParentId);
              workOrdersUrgent.Remove(ind);
          }             
        }
        List<FeedItem> feedsUrgent=[SELECT ParentId FROM FeedItem WHERE ParentId in : workOrdersUrgent and CreatedDate >=:twohourAgoUrgent];
         for(FeedItem feed: feedsUrgent)
        {
              if(workOrdersUrgent.Contains(feed.ParentId)){
              integer ind= workOrdersUrgent.indexOf(feed.ParentId);
              workOrdersUrgent.Remove(ind);
          }             
        }
        }
        
        //Check For Normal//
            if(workOrdersNormal.size()>0){
         List<Service_Resource_Conversation__c> broadCastsNormal= [select ID,Work_Order__c from Service_Resource_Conversation__c where Work_Order__c in :workOrdersNormal and CreatedDate >=:threehourAgoNormal];
        
        for(Service_Resource_Conversation__c broadCast: broadCastsNormal)
        {
              if(workOrdersNormal.Contains(broadCast.Work_Order__c)){
              integer ind= workOrdersNormal.indexOf(broadCast.Work_Order__c);
              workOrdersNormal.Remove(ind);
          }             
        }
        
        list<Note> notesNormal= [select ID, ParentId from Note where ParentId in :workOrdersNormal and CreatedDate >=:threehourAgoNormal];
        for(Note note: notesNormal)
        {
              if(workOrdersNormal.Contains(note.ParentId)){
              integer ind= workOrdersNormal.indexOf(note.ParentId);
              workOrdersNormal.Remove(ind);
          }             
        }
        List<FeedItem> feedsNormal=[SELECT ParentId FROM FeedItem WHERE ParentId in : workOrdersNormal and CreatedDate >=:threehourAgoNormal];
         for(FeedItem feed: feedsNormal)
        {
              if(workOrdersNormal.Contains(feed.ParentId)){
              integer ind= workOrdersNormal.indexOf(feed.ParentId);
              workOrdersNormal.Remove(ind);
          }             
        }
        
            }
        List<WorkOrder> JeopardyWOS= New List<WorkOrder>();
        for (WorkOrder WO : WOs) {
            
              if(workOrdersCritial.contains(WO.id) || workOrdersUrgent.contains(WO.id)||workOrdersNormal.contains(WO.id))
                 {
                     if(WO.In_Jeopardy_Reason__c != 'Follow Up WO - No Activity')
                     {
                     WO.In_Jeopardy__c=True;
                     WO.In_Jeopardy_Reason__c='Follow Up WO - No Activity';
                         JeopardyWOS.add(WO);
                     }
                 }
            else if(WO.In_Jeopardy_Reason__c == 'Follow Up WO - No Activity')
            {
                WO.In_Jeopardy__c=false;
                WO.In_Jeopardy_Reason__c=null;
                JeopardyWOS.add(WO);
            }
            }
        if(JeopardyWOS.size()>0)
        {
            try
            {
                update JeopardyWOS;
            }
            catch(Exception ex)
            {
                ErrorLogger.logError('Schedule Apex','FollowUpWorkOrderNoActivityCheck','execute',ex.getMessage(),ex,null);
            } 
            

        }
        }
    }
}
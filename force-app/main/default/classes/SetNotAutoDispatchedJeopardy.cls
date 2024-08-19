public class SetNotAutoDispatchedJeopardy  implements Database.Batchable<sObject>  {
    public static final String WORKORDERSTATUS = 'New';
     public Database.QueryLocator start(Database.BatchableContext bc){
        DateTime hourAgoTime = System.now().addMinutes(-1440);
        Boolean trueValue= true;
        Boolean falseValue= false;
         
        String query = 'select id,In_Jeopardy__c,In_Jeopardy_Reason__c,Status,CreatedDate,Auto_Broadcast__c,(select id,FSL__InJeopardy__c,FSL__InJeopardyReason__c from ServiceAppointments) from WorkOrder where Auto_Broadcast__c=:trueValue and In_Jeopardy__c=:falseValue and Status=:WORKORDERSTATUS and CreatedDate<=:hourAgoTime' ;
        return Database.getQueryLocator(query);
    }
        public void execute(Database.BatchableContext bc, List<WorkOrder> WorkOrderList) 
    {
        
        List<ServiceAppointment> SAtoUpdate= New List<ServiceAppointment>();
        List<WorkOrder> WOs= WorkOrderList;
     
        if(WOs!=null)
        {
        for (WorkOrder WO : WOs) {
             WO.In_Jeopardy__c=true;
             WO.In_Jeopardy_Reason__c='Not Auto-Dispatched';
   			List<ServiceAppointment> SAList= WO.ServiceAppointments;
            For(ServiceAppointment SA:SAList)
                    {
                        SA.FSL__InJeopardy__c=true;
                        SA.FSL__InJeopardyReason__c='Not Auto-Dispatched';
                        SAtoUpdate.add(SA);
                    }
            
        }
        if(WOs.size()>0)
        {
            try
            {
               update WOs;
                update SAtoUpdate;
            }
            catch(Exception ex)
            {
                //ErrorLogger.logError('Schedule Apex','FollowUpWorkOrderNoActivityCheck','execute',ex.getMessage(),ex,null);
            } 
        }
        }
        
    }
     public void finish(Database.BatchableContext bc){
        System.scheduleBatch(new SetNotAutoDispatchedJeopardy(), 'setJeopardyNotDispatched', 60);
        System.debug('Batch executed successfully');
    }
}
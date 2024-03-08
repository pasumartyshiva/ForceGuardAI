/*
*********************************************************
Apex Class Name    : UpdateServiceResourcesStatusToPending
Created Date       : January 17, 2024
@description       : This Batch Apex updates the status of Service Resources from 'Active' to 'Pending' who haven't completed any 
                     ‘Fitting’ or 'Follow-up' WorkOrders in last 90 days. 
@author            : Rakshit Kumar
*/
public class UpdateServiceResourcesStatusToPending implements Database.Batchable<sObject>{
    
    public static final String SERVICERESOURCEACTIVESTATUS = 'Active';
    public static final List<String> WORKORDERSTATUS = new List<String>{'Completed','Approved for Payment','Extracted for Payment','Closed'};
    public static final List<String> WORKORDERTYPES = new List<String>{'Fitting','Follow-Up'}; 
    public static final String SERVICERESOURCEPENDINGSTATUS = 'Pending'; 
    public static final Date TODAYDATE = Date.valueof(System.today());
    public Database.QueryLocator start(Database.BatchableContext bc){
        String query = 'Select Id, Name, Status__c From ServiceResource Where Status__c= :SERVICERESOURCEACTIVESTATUS And Start_Date__c < LAST_N_DAYS:90';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<ServiceResource> resourcesList){
        List<Id> workOrderIds = new List<Id>();
        Map<Id,Integer> psrWorkOrderCountMap = new Map<Id,Integer>();
        Set<Id> psrIds = new Set<Id>();
        List<ServiceResource> psrListToUpdate = new List<ServiceResource>();
        for(ServiceResource res : resourcesList){
            psrIds.add(res.Id);
        }
        List<AssignedResource> assignedResources = [SELECT id, ServiceResourceId, ServiceAppointmentId, TYPEOF ServiceAppointment.ParentRecord 
                                                    WHEN WorkOrder 
                                                    THEN Id, Status, WorkType.Name, Completion_Date__c END
                                                    FROM AssignedResource
                                                    WHERE ServiceResourceId IN :psrIds];
        for(AssignedResource a : assignedResources){
            WorkOrder wo = a.ServiceAppointment.ParentRecord;
            if(WORKORDERSTATUS.contains(wo.Status) && WORKORDERTYPES.contains(wo.WorkType.Name)){
                if(wo.Completion_Date__c != null && Date.valueof(wo.Completion_Date__c).daysBetween(TODAYDATE)<=90){
                    if(psrWorkOrderCountMap.containsKey(a.ServiceResourceId)){
                        psrWorkOrderCountMap.put(a.ServiceResourceId,psrWorkOrderCountMap.get(a.ServiceResourceId) +1) ;
                    }
                    
                    else{
                        psrWorkOrderCountMap.put(a.ServiceResourceId,1);
                    }
                }
            }
        }
        for(ServiceResource psr : resourcesList){
            if(!psrWorkOrderCountMap.containsKey(psr.Id)){
                psr.Status__c = SERVICERESOURCEPENDINGSTATUS;
                psrListToUpdate.add(psr);
            }
        }
        if(psrListToUpdate.size()>0){
            try{
                update psrListToUpdate;
            }catch(Exception ex){
                system.debug(ex.getMessage());
                //ErrorLogger.logError('Batch Apex','UpdateServiceResourcesStatusToPending','execute',ex.getMessage(),ex,null);
            } 
        }
        
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('Batch executed successfully');
    }
}
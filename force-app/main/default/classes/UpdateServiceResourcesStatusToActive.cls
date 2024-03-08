/*
*********************************************************
Apex Class Name    : UpdateServiceResourcesStatusToActive
Created Date       : January 15, 2024
@description       : This Batch Apex updates the status of Service Resources from 'In Training' to 'Active' who have completed at least 2
                     ‘Observation Fitting’ WorkOrders. 
@author            : Rakshit Kumar
*/
public class UpdateServiceResourcesStatusToActive implements Database.Batchable<sObject> {
    
    public static final List<String> WORKORDERSTATUS = new List<String>{'Completed','Approved for Payment','Extracted for Payment','Closed'};
    public static final String SERVICERESOURCETRAININGSTATUS = 'In Training'; 
    public static final String SERVICERESOURCEACTIVESTATUS = 'Active';
    public static final String WORKORDERTYPE = 'Observation Fitting';
    public Database.QueryLocator start(Database.BatchableContext bc){
        
        String query = 'Select Id, Name, Status__c From ServiceResource Where Status__c =:SERVICERESOURCETRAININGSTATUS';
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
                                                    THEN Id, Status, WorkType.Name END
                                                    FROM AssignedResource
                                                    WHERE ServiceResourceId IN :psrIds];
        for(AssignedResource a : assignedResources){
            WorkOrder wo = a.ServiceAppointment.ParentRecord;
            if(WORKORDERSTATUS.contains(wo.Status) && wo.WorkType.Name == WORKORDERTYPE && !workOrderIds.contains(wo.Id)){
                workOrderIds.add(wo.Id);
                if(psrWorkOrderCountMap.containsKey(a.ServiceResourceId)){
                    psrWorkOrderCountMap.put(a.ServiceResourceId,psrWorkOrderCountMap.get(a.ServiceResourceId) +1) ;
                }
                
                else{
                    psrWorkOrderCountMap.put(a.ServiceResourceId,1);
                }
            }
        }
        for(ServiceResource psr : resourcesList){
            if(psrWorkOrderCountMap.containsKey(psr.Id) && psrWorkOrderCountMap.get(psr.Id)>=2){
                psr.Status__c = SERVICERESOURCEACTIVESTATUS;
                psrListToUpdate.add(psr);
            }
        }
        if(psrListToUpdate.size()>0){
            try{
                update psrListToUpdate;
            }catch(Exception ex){
               // ErrorLogger.logError('Batch Apex','UpdateServiceResourcesStatusToActive','execute',ex.getMessage(),ex,null);
            } 
        }
        
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('Batch executed successfully');
    }
}
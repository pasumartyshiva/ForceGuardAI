public without sharing class AssignedResourceTriggerHandler {

    public static void updateSAFields(List<AssignedResource> assignedResourceList) {

        Set<Id> serviceApptIds = new Set<Id>();
        for (AssignedResource assignedResource : assignedResourceList) {
            serviceApptIds.add(assignedResource.ServiceAppointmentId);
        }

        Map<Id, ServiceAppointment> servAppts = new Map<Id, ServiceAppointment>([
                SELECT ID,Assigned_Resource__c,Status, SchedStartTime, TYPEOF ParentRecord WHEN WorkOrder THEN 
            Id,Assigned_Resource__c,Total_Roundtrip_Mileage__c END FROM ServiceAppointment WHERE ID IN :serviceApptIds
        ]);

        Set<Id> ServiceApptIDsToUpdate = new Set<Id>();
        Set<Id> SAUpdatedIDs = new Set<Id>();
        List<WorkOrder> WOtoUpdate= new List<WorkOrder>();

        for (AssignedResource assignedResource : assignedResourceList) {

            System.debug('Looking at Assigned Resource: ' + assignedResource.Id);
            System.debug('Service Appointment: ' + assignedResource.ServiceAppointmentId);
            System.debug('Service Resource: ' + assignedResource.ServiceResourceId);

            if (servAppts.containsKey(assignedResource.ServiceAppointmentId))
            {

                if (Trigger.isAfter && Trigger.isDelete)
                {
                    if (servAppts.get(assignedResource.ServiceAppointmentId).Assigned_Resource__c == assignedResource.ServiceResourceId)
                    {
                        WorkOrder WO = servAppts.get(assignedResource.ServiceAppointmentId).ParentRecord;
                        
                        System.debug('Clearing Assigned_Resource__c on AssignedResource delete');
                        servAppts.get(assignedResource.ServiceAppointmentId).Assigned_Resource__c = null ;
                        ServiceApptIDsToUpdate.add(assignedResource.ServiceAppointmentId);

                        //Clear Scheduled Start Time on Work Order
                        WO.Scheduled_Service_Appt_Time__c = null;
                        if(WOtoUpdate.indexof(WO)<0)
                        {
                        WOtoUpdate.add(WO);
                        }
                    }
                }
                else if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate))
                {
                    decimal roundTrip = 0;
                    WorkOrder WO = servAppts.get(assignedResource.ServiceAppointmentId).ParentRecord;
                    if(assignedResource.FSL__EstimatedTravelDistanceFrom__c != null && assignedResource.FSL__EstimatedTravelDistanceTo__c != null)
                    {
                        roundTrip= assignedResource.FSL__EstimatedTravelDistanceFrom__c + assignedResource.FSL__EstimatedTravelDistanceTo__c;
                    }
                    if (servAppts.get(assignedResource.ServiceAppointmentId).Assigned_Resource__c != assignedResource.ServiceResourceId)
                    {
                        System.debug('Setting Assigned_Resource__c on AssignedResource insert or update');
                        servAppts.get(assignedResource.ServiceAppointmentId).Assigned_Resource__c = assignedResource.ServiceResourceId;
                        WO.Assigned_Resource__c = assignedResource.ServiceResourceId;
						WO.Total_Roundtrip_Mileage__c = roundTrip;
                        
                        //Set ServiceAppointment and WorkOrder status to Dispatched, copy scheduled start time on Work Order
                        if(servAppts.get(assignedResource.ServiceAppointmentId).Status == 'Scheduled')
                        {
                            servAppts.get(assignedResource.ServiceAppointmentId).Status = 'Dispatched';
                            WO.Status = 'Dispatched';
                            WO.Scheduled_Service_Appt_Time__c = servAppts.get(assignedResource.ServiceAppointmentId).SchedStartTime;
                        }
                        WOtoUpdate.add(WO);
                        ServiceApptIDsToUpdate.add(assignedResource.ServiceAppointmentId);
                    }
                    else if(WO.Total_Roundtrip_Mileage__c != roundTrip)
                    {
                        WO.Total_Roundtrip_Mileage__c = roundTrip;
                        WOtoUpdate.add(WO);
                    }
                }
            }
        }   
        System.debug('Have this many SAs to update: ' + ServiceApptIDsToUpdate.size());

        if (!ServiceApptIDsToUpdate.isEmpty()){
         
            List<ServiceAppointment> serviceApptsToUpdate = new List<ServiceAppointment>();

            for (Id thisSAId : ServiceApptIDsToUpdate){
                serviceApptsToUpdate.add(servAppts.get(thisSAId));
            }

            update serviceApptsToUpdate;

            
        }
        If(!WOtoUpdate.isEmpty())
        {
          Update WOtoUpdate;  
        }
    }

}
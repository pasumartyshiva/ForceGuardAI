public without sharing class AssignedResourceTriggerHandler {

    public static void updateSAFields(List<AssignedResource> assignedResourceList) {

        Set<Id> serviceApptIds = new Set<Id>();
        for (AssignedResource assignedResource : assignedResourceList) {
            serviceApptIds.add(assignedResource.ServiceAppointmentId);
        }

        Map<Id, ServiceAppointment> servAppts = new Map<Id, ServiceAppointment>([
                SELECT ID,Assigned_Resource__c,Status, TYPEOF ParentRecord WHEN WorkOrder THEN 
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
                        System.debug('Clearing Assigned_Resource__c on AssignedResource delete');
                        servAppts.get(assignedResource.ServiceAppointmentId).Assigned_Resource__c = null ;
                        ServiceApptIDsToUpdate.add(assignedResource.ServiceAppointmentId);
                    }
                }
                else if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate))
                {
                    if (servAppts.get(assignedResource.ServiceAppointmentId).Assigned_Resource__c != assignedResource.ServiceResourceId)
                    {
                        System.debug('Setting Assigned_Resource__c on AssignedResource insert or update');
                        servAppts.get(assignedResource.ServiceAppointmentId).Assigned_Resource__c = assignedResource.ServiceResourceId;
                        WorkOrder WO=servAppts.get(assignedResource.ServiceAppointmentId).ParentRecord;
                        WO.Assigned_Resource__c=assignedResource.ServiceResourceId;
                        if(assignedResource.FSL__EstimatedTravelDistanceFrom__c!=null && assignedResource.FSL__EstimatedTravelDistanceTo__c!=null)
                        {
                        WO.Total_Roundtrip_Mileage__c= assignedResource.FSL__EstimatedTravelDistanceFrom__c + assignedResource.FSL__EstimatedTravelDistanceTo__c;
                        }
                        WOtoUpdate.add(WO);
                        if(servAppts.get(assignedResource.ServiceAppointmentId).Status=='Scheduled')
                        {
                            servAppts.get(assignedResource.ServiceAppointmentId).Status='Dispatched';
                        }
                        ServiceApptIDsToUpdate.add(assignedResource.ServiceAppointmentId);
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
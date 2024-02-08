public without sharing class AssignedResourceTriggerHandler {

    public static void updateSAFields(List<AssignedResource> assignedResourceList) {

        Set<Id> serviceApptIds = new Set<Id>();
        for (AssignedResource assignedResource : assignedResourceList) {
            serviceApptIds.add(assignedResource.ServiceAppointmentId);
        }

        Map<Id, ServiceAppointment> servAppts = new Map<Id, ServiceAppointment>([
                SELECT Id, Status, Assigned_Resource__c
                FROM ServiceAppointment
                WHERE Id IN :serviceApptIds
        ]);

        Set<Id> ServiceApptIDsToUpdate = new Set<Id>();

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
    }

}
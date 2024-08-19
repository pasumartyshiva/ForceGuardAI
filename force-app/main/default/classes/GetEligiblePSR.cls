public class GetEligiblePSR {

    @InvocableMethod(label='Get Eligible PSRs' description='Get All Eligible PSRs for the Work Order')
    public static List<List<ServiceResource>> getPSR (List<FlowInput> input) 
    {
        String ServicePolicyName = input[0].ServicePolicyName;
        String ServiceAppointmentId = input[0].ServiceAppointmentId;
         
        //Get Scheduling Policy Id
        FSL__Scheduling_Policy__c sp = [select id from FSL__Scheduling_Policy__c where Name = :ServicePolicyName limit 1];
        
        if (ServiceAppointmentId != NULL && sp != NULL) {
            FSL.GradeSlotsService gss = new FSL.GradeSlotsService(sp.id, ServiceAppointmentId);
            FSL.AdvancedGapMatrix results = gss.GetGradedMatrix(false);
            List<ID> PSRs = New List<ID> (results.ResourceIDToScheduleData.keySet());
            
            List<ServiceResource> srList = [SELECT Id FROM ServiceResource WHERE Id IN :PSRs limit 10];
            List<List<ServiceResource>> PSRList= New List<List<ServiceResource>>() ; 
            PSRList.add(srList);
            return PSRList;
        } 
        else
            return null;
    }
    public class FlowInput {
        @InvocableVariable (label='Service Policy Name' description='Name of the Scheduling Policy' required=true)
        public string ServicePolicyName;
        
        @InvocableVariable(label='Service Appointment Id' description='Service Appointment Id' required=true)
        public string ServiceAppointmentId;
    }
}
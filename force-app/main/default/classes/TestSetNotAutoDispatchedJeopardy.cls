@istest
public class TestSetNotAutoDispatchedJeopardy {

 @testsetup
    public static void testDataSetUp(){
       List<User> u = TestUtils.prepareUsers('System Administrator',2);
        insert u;
        ServiceResource resource1 = TestUtils.prepareServiceResource('Active', u[0].Id);
        ServiceResource resource2 = TestUtils.prepareServiceResource('Active', u[1].Id);
        insert resource1;
        insert resource2;
        List<WorkType> workTypes = TestUtils.prepareWorkTypes();
        insert workTypes;
        DateTime threehourAgoNormal = System.now().addMinutes(-1500);
        List<WorkOrder> CriticalworkOrders = TestUtils.prepareCriticalWorkOrders(workTypes,4);
        
        CriticalworkOrders[0].In_Jeopardy__c=false;
        
        insert CriticalworkOrders;
        Test.setCreatedDate(CriticalworkOrders[0].id,threehourAgoNormal);
        List<WorkOrder> UrgentworkOrders = TestUtils.prepareUrgentWorkOrders(workTypes,4);
        insert UrgentworkOrders;
        Test.setCreatedDate(UrgentworkOrders[0].id,threehourAgoNormal);
       List<WorkOrder> NormalworkOrders = TestUtils.prepareNormalWorkOrders(workTypes,4);
        insert NormalworkOrders;
        
        //Test.setCreatedDate(NormalworkOrders[0].id,threehourAgoNormal);
        
        List<WorkOrder> observationFittingWorkOrders = [Select Id, WorkType.Name, Status from WorkOrder Where WorkType.Name = 'Follow-Up'];
        
        for (Integer count=0; count<12; count++)
        {
           Test.setCreatedDate(observationFittingWorkOrders[count].id,threehourAgoNormal);
        }
        
        List<WorkOrder> nonObservationFittingWorkOrders = [Select Id, WorkType.Name, Status from WorkOrder Where WorkType.Name != 'Follow-Up'];
        //List<ServiceAppointment> observationFittingAppointments = TestUtils.prepareServiceAppointments(observationFittingWorkOrders);
        List<ServiceAppointment> nonObservationFittingAppointments = TestUtils.prepareServiceAppointments(nonObservationFittingWorkOrders);
        //insert observationFittingAppointments;
        insert nonObservationFittingAppointments;
       
        
        
         List<ServiceAppointment> observationFittingAppointments = TestUtils.prepareServiceAppointments(observationFittingWorkOrders);
        //List<ServiceAppointment> nonObservationFittingAppointments = TestUtils.prepareServiceAppointments(nonObservationFittingWorkOrders);
        insert observationFittingAppointments;
        //insert nonObservationFittingAppointments;
       OperatingHours hours = TestUtils.prepareOperatingHours();
        insert hours;
        ServiceTerritory territory = TestUtils.prepareServiceTerritory(hours.Id);
        insert territory;
        ServiceTerritoryMember member1 = TestUtils.prepareServiceTerritoryMembers(resource1.Id, territory.Id);
        ServiceTerritoryMember member2 = TestUtils.prepareServiceTerritoryMembers(resource2.Id, territory.Id);
        List<ServiceTerritoryMember> members = new List<ServiceTerritoryMember>{member1,member2};
            insert members;
      FSL.GlobalAPIS.addStatusTransition('New', 'Scheduled');
      FSL.GlobalAPIS.addStatusTransition('Scheduled', 'New');
      FSL.GlobalAPIS.addStatusTransition('Scheduled', 'Dispatched');
      FSL.GlobalAPIS.addStatusTransition('Dispatched', 'New');
        
     


 
        
        
    
  
}
     @istest
    public static void testAutoDispatchedJeopardy(){
        Test.startTest();
       
        Database.executeBatch(new SetNotAutoDispatchedJeopardy());
        
        Test.stopTest();

        
        }

}
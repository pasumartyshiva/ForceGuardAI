@isTest
public class WorkOrder_CandidatesSelectorTest {
    
   @isTest public static void WorkOrder_CandidatesSelector()
   {
        List<User> u = TestUtils.prepareUsers('System Administrator',2);
        insert u;
        ServiceResource resource1 = TestUtils.prepareServiceResource('Active', u[0].Id);
        ServiceResource resource2 = TestUtils.prepareServiceResource('Active', u[1].Id);
        insert resource1;
        insert resource2;
        List<WorkType> workTypes = TestUtils.prepareWorkTypes();
        insert workTypes;
        List<WorkOrder> workOrders = TestUtils.prepareWorkOrders(workTypes);
        insert workOrders;
        List<WorkOrder> observationFittingWorkOrders = [Select Id, WorkType.Name, Status from WorkOrder Where WorkType.Name = 'Observation Fitting'];
        List<WorkOrder> nonObservationFittingWorkOrders = [Select Id, WorkType.Name, Status from WorkOrder Where WorkType.Name != 'Observation Fitting'];
        List<ServiceAppointment> observationFittingAppointments = TestUtils.prepareServiceAppointments(observationFittingWorkOrders);
        List<ServiceAppointment> nonObservationFittingAppointments = TestUtils.prepareServiceAppointments(nonObservationFittingWorkOrders);
        insert observationFittingAppointments;
        insert nonObservationFittingAppointments;
       OperatingHours hours = TestUtils.prepareOperatingHours();
        insert hours;
        ServiceTerritory territory = TestUtils.prepareServiceTerritory(hours.Id);
        insert territory;
        ServiceTerritoryMember member1 = TestUtils.prepareServiceTerritoryMembers(resource1.Id, territory.Id);
        ServiceTerritoryMember member2 = TestUtils.prepareServiceTerritoryMembers(resource2.Id, territory.Id);
        List<ServiceTerritoryMember> members = new List<ServiceTerritoryMember>{member1,member2};
            insert members;
       
        Test.startTest();
          
      list<WorkOrder_CandidatesSelectorData> cadidates=WorkOrder_CandidatesSelectorController.getCandidates('Standard Policy',observationFittingAppointments[0].Id,'ServiceAppointment');
        Test.stopTest();
   }
}
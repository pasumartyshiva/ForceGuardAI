@isTest
public class AssignedResourceTriggerTest {
  @isTest static void TestAssignedResourceTrigger(){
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
      FSL.GlobalAPIS.addStatusTransition('New', 'Scheduled');
      FSL.GlobalAPIS.addStatusTransition('Scheduled', 'New');
      FSL.GlobalAPIS.addStatusTransition('Scheduled', 'Dispatched');
      FSL.GlobalAPIS.addStatusTransition('Dispatched', 'New');
        Test.startTest();
          AssignedResource ar = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[1].Id);
        List<AssignedResource> assignedResources = new List<AssignedResource>{ar};
            insert assignedResources;
        ar.ServiceResourceId=resource2.Id;
        List<AssignedResource> assignedResourcesupdate = new List<AssignedResource>();
        assignedResourcesupdate.add(ar);
        update assignedResourcesupdate;
		observationFittingAppointments[1].Status='New';
        List<ServiceAppointment> serviceApptsupdate = new List<ServiceAppointment>();
        serviceApptsupdate.add(observationFittingAppointments[1]);
        update serviceApptsupdate;
        Test.stopTest();
  }}
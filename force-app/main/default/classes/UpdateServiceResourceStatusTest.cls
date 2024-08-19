/*
*********************************************************
Apex Class Name    : UpdateServiceResourceStatusTest
Created Date       : January 22, 2024
@description       : This test class covers the code coverage of 3 apex classes-
                      1. UpdateServiceResourceStatus 
                      2. UpdateServiceResourcesStatusToActive
                      3. UpdateServiceResourcesStatusToPending
@author            : Rakshit Kumar
*/
@isTest
public class UpdateServiceResourceStatusTest {
    
    @testsetup
    public static void testDataSetUp(){
        List<User> u = TestUtils.prepareUsers('System Administrator',3);
        insert u;
        Schema.Location Loc1= New Schema.Location();
     loc1.Name='Mobile Location1';
     loc1.IsMobile=true;
     loc1.IsInventoryLocation=true;
     insert loc1;
        Schema.Location Loc2= New Schema.Location();
     loc2.Name='Mobile Location2';
     loc2.IsMobile=true;
     loc2.IsInventoryLocation=true;
     insert loc2;
        Schema.Location Loc3= New Schema.Location();
     loc3.Name='Mobile Location3';
     loc3.IsMobile=true;
     loc3.IsInventoryLocation=true;
     insert loc3;
        ServiceResource resource1 = TestUtils.prepareServiceResource('In Training', u[0].Id);
        resource1.LocationId=loc1.Id;
        ServiceResource resource2 = TestUtils.prepareServiceResource('Active', u[1].Id);
        resource2.LocationId=loc2.Id;
        ServiceResource resource3 = TestUtils.prepareServiceResource('Active', u[2].Id);
        resource3.LocationId=loc3.Id;
        insert resource1;
        insert resource2;
        insert resource3;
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
        ServiceTerritoryMember member3 = TestUtils.prepareServiceTerritoryMembers(resource3.Id, territory.Id);
        List<ServiceTerritoryMember> members = new List<ServiceTerritoryMember>{member1,member2,member3};
            insert members;
        FSL.GlobalAPIS.addStatusTransition('New', 'Scheduled');
        FSL.GlobalAPIS.addStatusTransition('Scheduled', 'Dispatched');
        FSL.GlobalAPIS.addStatusTransition('Dispatched', 'On-Site');
        FSL.GlobalAPIS.addStatusTransition('On-Site', 'Completed');
        AssignedResource ar1 = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[0].Id);
        AssignedResource ar2 = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[1].Id);
        AssignedResource ar3 = TestUtils.prepareAssignedResources(resource2.Id, nonObservationFittingAppointments[0].Id);
        AssignedResource ar4 = TestUtils.prepareAssignedResources(resource2.Id, nonObservationFittingAppointments[1].Id);
        List<AssignedResource> assignedResources = new List<AssignedResource>{ar1,ar2,ar3,ar4};
            insert assignedResources;
        observationFittingAppointments[0].status = 'On-Site';
        observationFittingAppointments[1].status = 'On-Site';
        update observationFittingAppointments;
        observationFittingWorkOrders[0].status = 'Completed';
        observationFittingWorkOrders[1].status = 'Completed';
        update observationFittingWorkOrders;
        }
    
    @istest
    public static void testUpdateServiceResourceStatus(){
        Test.startTest();
        UpdateServiceResourceStatus sc = new UpdateServiceResourceStatus();
        sc.execute(null);
        Test.stopTest();
        List<ServiceResource> resources = [Select Id, Name, Status__c  From ServiceResource Where Status__c = 'Pending' ];
        System.assertEquals(2,resources.size(),'Status of 2 Service Resource should be changed to Pending');
    }
}
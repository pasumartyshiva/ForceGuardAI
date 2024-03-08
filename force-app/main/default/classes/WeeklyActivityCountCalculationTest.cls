@isTest
public class WeeklyActivityCountCalculationTest {
 @isTest static void TestWeeklyActivityCountCalculation(){
        List<User> u = TestUtils.prepareUsers('System Administrator',2);
        insert u;
     Schema.Location Loc= New Schema.Location();
     loc.Name='Mobile Location1';
     loc.IsMobile=true;
     loc.IsInventoryLocation=true;
     insert loc;
        ServiceResource resource1 = TestUtils.prepareServiceResource('Active', u[0].Id);
        //ServiceResource resource2 = TestUtils.prepareServiceResource('Active', u[1].Id);
     //resource1.Weekly_Activity_Count__c=0; 
     //resource1.LocationId=null;
     
     resource1.LocationId=loc.Id;
     insert resource1;
     ServiceResource res=[select LocationId,Location.Name from ServiceResource];
     List<ServiceResource> reslist=[select LocationId,Location.Name from ServiceResource where LocationId=:res.LocationId];
     
     
     system.debug('TestResource'+res+'. '+reslist);
     //resource1.LocationId=;
     update resource1;
        //insert resource2;
        //List<WorkType> workTypes = TestUtils.prepareWorkTypes();
        List<String> workTypes = new List<String>{'Fitting','Follow-Up','Attempt to Fit','PSR Training','In-Service','Equipment Retrieval','Document Collection'};
            List<WorkType> workTypesList = new List<WorkType>();    
        for(String name : workTypes) {
            WorkType wt = new WorkType();
            wt.Name = name;
            wt.EstimatedDuration = 7;
            wt.Base_Activity_Count__c=1;
            wt.Base_Fee__c=100;
            wt.Base_Fee_Range__c=150;
            wt.Include_in_Weekly_Activity_Count__c=true;
            workTypesList.add(wt);}
        insert workTypesList;
     List<WorkOrder> workOrders = new List<WorkOrder>();
      for(WorkType wt : workTypesList){
    
        WorkOrder wo = new WorkOrder();
        wo.WorkTypeId = wt.Id;
        wo.Status = 'New';
        wo.Priority='Normal';
          wo.Fee_for_Service__c=200;
        workOrders.add(wo);
      }
        //List<WorkOrder> workOrders = TestUtils.prepareWorkOrders(workTypesList);
        insert workOrders;
        List<WorkOrder> observationFittingWorkOrders = [Select Id, WorkType.Name, Status from WorkOrder];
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
        //ServiceTerritoryMember member2 = TestUtils.prepareServiceTerritoryMembers(resource2.Id, territory.Id);
        List<ServiceTerritoryMember> members = new List<ServiceTerritoryMember>{member1};
            insert members;
      FSL.GlobalAPIS.addStatusTransition('New', 'Scheduled');
      FSL.GlobalAPIS.addStatusTransition('Scheduled', 'New');
      FSL.GlobalAPIS.addStatusTransition('Scheduled', 'Dispatched');
      FSL.GlobalAPIS.addStatusTransition('Dispatched', 'New');
      AssignedResource ar = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[0].Id);
     AssignedResource ar1 = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[1].Id);
     AssignedResource ar2 = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[2].Id);
     AssignedResource ar3 = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[3].Id);
     AssignedResource ar4 = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[4].Id);
     AssignedResource ar5 = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[5].Id);
     AssignedResource ar6 = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[6].Id);
     //AssignedResource ar2 = TestUtils.prepareAssignedResources(resource2.Id, observationFittingAppointments[1].Id);
        List<AssignedResource> assignedResources = new List<AssignedResource>{ar,ar1,ar2,ar3,ar4,ar5,ar6};
            insert assignedResources;
     observationFittingAppointments[0].SchedStartTime=date.today();
     update observationFittingAppointments[0];
     //observationFittingAppointments[1].SchedStartTime=date.today();
     //update observationFittingAppointments[1];
        //ar.ServiceResourceId=resource2.Id;
        //List<AssignedResource> assignedResourcesupdate = new List<AssignedResource>();
        //assignedResourcesupdate.add(ar);
        //update assignedResourcesupdate;
        Test.startTest();
        WeeklyActivityCountCalculation Calculate = new WeeklyActivityCountCalculation();
        Id batchId = Database.executeBatch(Calculate);
        Test.stopTest();
  }}
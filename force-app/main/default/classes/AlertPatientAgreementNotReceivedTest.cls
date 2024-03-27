@istest
public class AlertPatientAgreementNotReceivedTest {
 @istest   
Public Static void TestAlertPatientAgreementNotReceived()
{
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
        List<WorkOrder> workOrders = TestUtils.prepareFittingWorkOrders(workTypes,3);
        insert workOrders;
        Device_Download_Data__c DDD= New Device_Download_Data__c();
        DDD.First_Download_Date_Time__c=system.datetime.now()-4;
        DDD.Monitor_Serial__c='1234567';
    DDD.Work_Order__c=workOrders[0].Id;
    Insert DDD;
    list<RecordType> recordType= [Select ID from RecordType where DeveloperName='Fitting' and SobjectType='WorkOrder'];
    workOrders[1].Status='Patient Agreement Received';
    workOrders[1].In_Jeopardy__c=true;
    workOrders[1].RecordTypeId=recordType[0].Id;
     workOrders[1].In_Jeopardy_Reason__c='PA Not Received';
    update workOrders[1];
    
    workOrders[2].In_Jeopardy__c=true;
    workOrders[2].RecordTypeId=recordType[0].Id;
     workOrders[2].In_Jeopardy_Reason__c='PA Not Received';
    update workOrders[2];
    list<RecordType> recordTypeSA= [Select ID from RecordType where DeveloperName='PSR_Deduction' and SobjectType='Service_Adjustment__c'];
        
    Service_Adjustment__c ServiceAdjust= new Service_Adjustment__c();
    ServiceAdjust.RecordTypeId=recordTypeSA[0].Id;
    ServiceAdjust.Deduction_Type__c='PA received greater than 72 hours after fitting was complete';
    ServiceAdjust.Work_Order__c=workOrders[0].Id;
    ServiceAdjust.Date_of_Service__c=System.Date.Today();
    Insert ServiceAdjust;
    Device_Download_Data__c DDD2= New Device_Download_Data__c();
        DDD2.First_Download_Date_Time__c=system.datetime.now()-4;
        DDD2.Monitor_Serial__c='1234567';
    DDD2.Work_Order__c=workOrders[1].Id;
    Insert DDD2;
    
    List<Device_Download_Data__c> device=[Select Id from Device_Download_Data__c];
    system.debug('DDD-'+device);
    
     
       
        
        
         List<ServiceAppointment> FittingAppointments = TestUtils.prepareServiceAppointments(workOrders);
        //List<ServiceAppointment> nonObservationFittingAppointments = TestUtils.prepareServiceAppointments(nonObservationFittingWorkOrders);
        insert FittingAppointments;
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
        
          AssignedResource ar = TestUtils.prepareAssignedResources(resource1.Id, FittingAppointments[0].Id);
        List<AssignedResource> assignedResources = new List<AssignedResource>{ar};
            insert assignedResources;
         AssignedResource ar2 = TestUtils.prepareAssignedResources(resource1.Id, FittingAppointments[1].Id);
        List<AssignedResource> assignedResources2 = new List<AssignedResource>{ar2};
           insert assignedResources2;
         AssignedResource ar3 = TestUtils.prepareAssignedResources(resource1.Id, FittingAppointments[2].Id);
        List<AssignedResource> assignedResources3 = new List<AssignedResource>{ar3};
            insert assignedResources3;
    
    
    
    Test.startTest();
    AlertPatientAgreementNotReceived AlerPANOT = new AlertPatientAgreementNotReceived();
Id batchId = Database.executeBatch(AlerPANOT);
     Test.stopTest();
  
}
}
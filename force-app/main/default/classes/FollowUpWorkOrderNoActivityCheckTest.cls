@istest
public class FollowUpWorkOrderNoActivityCheckTest {
    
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
        DateTime threehourAgoNormal = System.now().addMinutes(-65);
        List<WorkOrder> CriticalworkOrders = TestUtils.prepareCriticalWorkOrders(workTypes,4);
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
        
          AssignedResource ar = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[1].Id);
        List<AssignedResource> assignedResources = new List<AssignedResource>{ar};
            insert assignedResources;
         AssignedResource ar2 = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[6].Id);
        List<AssignedResource> assignedResources2 = new List<AssignedResource>{ar2};
           insert assignedResources2;
         AssignedResource ar3 = TestUtils.prepareAssignedResources(resource1.Id, observationFittingAppointments[11].Id);
        List<AssignedResource> assignedResources3 = new List<AssignedResource>{ar3};
            insert assignedResources3;

      UrgentworkOrders[0].In_Jeopardy__c=True;
        UrgentworkOrders[0].In_Jeopardy_Reason__c='Follow Up WO - No Activity';
        update UrgentworkOrders[0]; 
            
        FeedItem feeditems= New FeedItem();
        feeditems.ParentId=UrgentworkOrders[0].id;
        feeditems.Body='test';
        Insert feeditems;
       
         Note notes= new Note();
        notes.ParentId=UrgentworkOrders[1].id;
        notes.Body='test urgent';
        notes.Title='test2';
        insert notes;
        
        
          FeedItem feeditemCritical= New FeedItem();
        feeditemCritical.ParentId=CriticalworkOrders[0].id;
       feeditemCritical.Body='test critical';
        Insert feeditemCritical;
       
         Note noteCritical= new Note();
        noteCritical.ParentId=CriticalworkOrders[2].id;
        noteCritical.Body='test';
        noteCritical.Title='test2';
        insert noteCritical;
        
        FeedItem feeditemUrgent= New FeedItem();
        feeditemUrgent.ParentId=NormalworkOrders[0].id;
        feeditemUrgent.Body='test';
        Insert feeditemUrgent;
       
         Note noteUrgent= new Note();
        noteUrgent.ParentId=NormalworkOrders[1].id;
        noteUrgent.Body='test';
        noteUrgent.Title='test2';
        insert noteUrgent;
        
        
    }
         @istest
    public static void testFolloUpWorkJeopardy(){
        Test.startTest();
        FollowUpWorkOrderNoActivityCheck sc = new FollowUpWorkOrderNoActivityCheck();
        Database.executeBatch(new FollowUpWorkOrderNoActivityCheck());
        
        Test.stopTest();

        
        }
 

}
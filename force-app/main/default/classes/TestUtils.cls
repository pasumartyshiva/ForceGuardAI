/**
* @date 14.03.2023
*/
@IsTest
public class TestUtils {
    public static List<Account> prepareAccounts(Integer quantity) {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; quantity > i; i++) {
            accounts.add(new Account(Name = 'accountName' + i));
        }
        return accounts;
    }
    
    public static List<Contact> prepareContacts(Id accountId, Integer quantity) {
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; quantity > i; i++) {
            contacts.add(
                new Contact(
                    FirstName = 'FirstNameContact',
                    LastName = 'LastNameContact',
                    AccountId = accountId
                )
            );
        }
        return contacts;
    }
    
    public static List<Opportunity> prepareOpportunities(Integer quantity) {
        List<Opportunity> opps = new List<Opportunity>();
        for (Integer i = 0; quantity > i; i++) {
            opps.add(
                new Opportunity(
                    Name = 'opportunity name ' + i,
                    CloseDate = Date.today().addDays(1),
                    StageName = Constants.Opportunity.STAGE_EARN_THE_RIGHT
                )
            );
        }
        return opps;
    }
    
    public static List<Department__c> prepareDepartments(Id accountId, Integer quantity) {
        List<Department__c> departments = new List<Department__c>();
        for (Integer i = 0; quantity > i; i++) {
            departments.add(
                new Department__c(
                    Account__c = accountId
                )
            );
        }
        return departments;
    }
    
    public static List<User> prepareUsers(String profileName, Integer quantity) {
        List<User> users = new List<User>();
        for (Integer i = 0; quantity > i; i++) {
            users.add(
                new User(
                    FirstName = 'FirstName',
                    LastName = 'LastName',
                    Email = 'test.user-{' + System.currentTimeMillis() + '}@email.com',
                    Username = 'test.user-{' + System.currentTimeMillis() + '}@email.com',
                    Alias = 'Alias',
                    EmailEncodingKey = 'UTF-8',
                    LanguageLocaleKey = 'en_US',
                    LocaleSidKey = 'en_US',
                    TimeZoneSidKey = 'Europe/Paris',
                    ProfileId = ProfileSelector.byName(profileName).Id
                )
            );
        }
        return users;
    }
    
    public static User getUser(String profileName) {
        return [
            SELECT Id
            FROM User
            WHERE Profile.Name = :profileName AND LastName = 'LastName'
        ];
    }
    
    public static ServiceResource prepareServiceResource(String status, Id userId){
        ServiceResource resource = new ServiceResource();
        resource.Name = 'Test Resource Name';
        resource.RelatedRecordId = userId;
        resource.Status__c = status;
        resource.IsActive = true;
        resource.Start_Date__c = Date.valueOf(System.now()-91);
        resource.Max_Travel_from_Home_Base__c='10';
        return resource;
    }
    
    public static List<WorkType> prepareWorkTypes(){
        List<String> workTypes = new List<String>{'Observation Fitting','Fitting','Follow-Up'};
            List<WorkType> workTypesList = new List<WorkType>();    
        for(String name : workTypes) {
            WorkType wt = new WorkType();
            wt.Name = name;
            wt.EstimatedDuration = 7;
            workTypesList.add(wt);
        }   
        return workTypesList;
    }
    
    public static List<WorkOrder> prepareWorkOrders(List<WorkType> workTypes){
        List<WorkOrder> workOrders = new List<WorkOrder>();
        String workTypeId;
        for(WorkType wt : workTypes){
            if(wt.Name == 'Observation Fitting'){
                workTypeId = wt.Id;
            }
            WorkOrder wo = new WorkOrder();
            wo.WorkTypeId = wt.Id;
            wo.Status = 'Completed';
            wo.Completion_Date__c = System.today()-25;
            workOrders.add(wo);
        }
        WorkOrder wo = new WorkOrder();
        wo.WorkTypeId = workTypeId;
        wo.Status = 'Completed';
        workOrders.add(wo);
        return workOrders;
    }
    public static List<WorkOrder> prepareFittingWorkOrders(List<WorkType> workTypes, integer count){
        List<WorkOrder> workOrders = new List<WorkOrder>();
        String workTypeId;
        for(WorkType wt : workTypes){
            if(wt.Name == 'Fitting'){
                workTypeId = wt.Id;
            }
        }
        for(integer i=0;i<count;i++)
        {
        WorkOrder wo = new WorkOrder();
        wo.WorkTypeId = workTypeId;
        wo.Status = 'In Progress';
            wo.Fitting_Completed_Date_Time__c=system.datetime.now()-4;
            wo.Fee_for_Service__c=165;
        workOrders.add(wo);
        }
        return workOrders;
    }
    
     public static List<WorkOrder> prepareCriticalWorkOrders(List<WorkType> workTypes, integer count){
        List<WorkOrder> workOrders = new List<WorkOrder>();
        String workTypeId;
        for(WorkType wt : workTypes){
            if(wt.Name == 'Follow-Up'){
                workTypeId = wt.Id;
            }}
         for( integer c=0;c<count; c++)
         {
        WorkOrder wo = new WorkOrder();
        wo.WorkTypeId = workTypeId;
        wo.Status = 'New';
        wo.Priority='Critical';
        workOrders.add(wo);
         }
        return workOrders;
    }
     public static List<WorkOrder> prepareUrgentWorkOrders(List<WorkType> workTypes, integer count){
        List<WorkOrder> workOrders = new List<WorkOrder>();
         String workTypeId;
        for(WorkType wt : workTypes){
            if(wt.Name == 'Follow-Up'){
                workTypeId = wt.Id;
            }}
         for( integer c=0;c<count; c++)
         {
        WorkOrder wo = new WorkOrder();
         
        wo.WorkTypeId = workTypeId;
        wo.Status = 'New';
        wo.Priority='Urgent';
             workOrders.add(wo);}
        return workOrders;
    }
    public static List<WorkOrder> prepareNormalWorkOrders(List<WorkType> workTypes, integer count){
        List<WorkOrder> workOrders = new List<WorkOrder>();
        String workTypeId;
        for(WorkType wt : workTypes){
            if(wt.Name == 'Follow-Up'){
                workTypeId = wt.Id;
            }}
        for( integer c=0;c<count; c++)
         {
        WorkOrder wo = new WorkOrder();
        wo.WorkTypeId = workTypeId;
        wo.Status = 'New';
        wo.Priority='Normal';
             workOrders.add(wo);}
        return workOrders;
    }
    
    public static List<ServiceAppointment> prepareServiceAppointments(List<WorkOrder> workOrders){
        List<ServiceAppointment> serviceAppointments = new List<ServiceAppointment>();
        for(WorkOrder workOrder : workOrders){
            ServiceAppointment sa = new ServiceAppointment();
            sa.ParentRecordId = workOrder.Id;
            sa.SchedStartTime = System.today()+1;
            sa.SchedEndTime = System.today()+30;
            serviceAppointments.add(sa);
        }
        return serviceAppointments;
    }
    
    public static AssignedResource prepareAssignedResources(Id serviceResourceId, Id serviceAppointmentId){
        AssignedResource ar = new AssignedResource();
        ar.ServiceAppointmentId  = serviceAppointmentId;
        ar.ServiceResourceId = serviceResourceId;
        ar.FSL__EstimatedTravelDistanceFrom__c=50;
        ar.FSL__EstimatedTravelDistanceTo__c=50;
        return ar;
    }
    
    public static ServiceTerritory prepareServiceTerritory(Id operatingHoursId){
        ServiceTerritory territory = new ServiceTerritory();
        territory.Name = '387-Pittsburgh Central';
        territory.OperatingHoursId = operatingHoursId;
        territory.IsActive = true;
        return territory;
    }
    
    public static OperatingHours prepareOperatingHours(){
        OperatingHours hours = new OperatingHours();
        hours.Name = 'Eastern Time Hours';
        return hours;
    }
    
    public static ServiceTerritoryMember prepareServiceTerritoryMembers(Id serviceResourceId, Id serviceTerritoryId){
        ServiceTerritoryMember member = new ServiceTerritoryMember();
        member.ServiceResourceId  = serviceResourceId;
        member.ServiceTerritoryId = serviceTerritoryId;
        member.EffectiveStartDate = System.today()-10;
        return member;
    }
    
    public static Case prepareCCR(){
        Case ccr = new Case();
        ccr.recordtype = [Select Name from RecordType where ID =:SObjectType.Case.getRecordTypeInfosByName().get('LifeVest CCR').getRecordTypeId()];
        ccr.Origin = 'Email';
        return ccr;
    }
    
}
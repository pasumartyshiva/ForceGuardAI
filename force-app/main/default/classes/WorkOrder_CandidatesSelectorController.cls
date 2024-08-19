public class WorkOrder_CandidatesSelectorController {
    
    public WorkOrder_CandidatesSelectorController() {
        WorkOrder_CandidatesSelectorData tmp = new WorkOrder_CandidatesSelectorData();
    }

    @auraenabled
    public static List<String> getSchedulingPoliciesName() {
		List<FSL__Scheduling_Policy__c> spList = [select id, Name from FSL__Scheduling_Policy__c order by name desc];
        
        List<String> results = new List<String>();
        
        for (FSL__Scheduling_Policy__c sp : spList)
            results.Add(sp.Name);
        return results;
    }
    
    
    @auraenabled
    public static List<WorkOrder_CandidatesSelectorData> getCandidates(String ServicePolicyName, string ObjectId, String SObjectName) {
        return getCandidatesFromWorkOrder(ServicePolicyName, ObjectId);
    }

    @auraenabled
    public static List<WorkOrder_CandidatesSelectorData> getCandidatesFromWorkOrder(String ServicePolicyName, String ServiceAppointmentId) {
       FSL__Scheduling_Policy__c sp = [select id from FSL__Scheduling_Policy__c where Name = :ServicePolicyName limit 1];
        
       if (ServiceAppointmentId != NULL && sp != NULL) {
            FSL.GradeSlotsService gss = new FSL.GradeSlotsService(sp.id, ServiceAppointmentId);
            FSL.AdvancedGapMatrix results = gss.GetGradedMatrix(false);
            List<WorkOrder_CandidatesSelectorData> candidates = parseResults(results, ServiceAppointmentId);
            return candidates;
        } else
            return null;
    }
    
    @auraenabled
    public static List<WorkOrder_CandidatesSelectorData> parseResults(FSL.AdvancedGapMatrix results, String ServiceAppointmentId) {
     
        List<WorkOrder_CandidatesSelectorData> candidates = new List<WorkOrder_CandidatesSelectorData>();
        Set<Id> srIds = results.ResourceIDToScheduleData.keySet();
        
        List<ServiceAppointment> saList = [SELECT Id, Duration, DurationType, Address FROM ServiceAppointment WHERE id = :ServiceAppointmentId limit 1];
        Address SAAddress = saList[0].Address;
        
        List<ServiceTerritoryMember> stmList = [SELECT Id, ServiceTerritoryId, ServiceTerritory.Name, ServiceResourceId, address
                                                    FROM ServiceTerritoryMember 
                                                    WHERE ServiceResourceId IN :srIds AND TerritoryType = 'P'];
        Map<ID,ServiceTerritoryMember> stmMap = new map<Id, ServiceTerritoryMember>();
        List<ServiceResource> srList = [SELECT Id, Name, Email__c, Phone_Number__c, Weekly_Activity_Count__c, Monthly_Fitting_Count__c, Primary_Language__c, Secondary_Languages__c,Has_Monitor__c,
                                         	Age_of_Oldest_Monitor__c FROM ServiceResource WHERE Id IN :srIds];
        Map<ID,ServiceResource> srMap = new map<Id, ServiceResource>(srList);
        
        for (ServiceTerritoryMember stm : stmList) {
           stmMap.put(stm.ServiceResourceId, stm); 
        }
        
        for (Id srId : results.ResourceIDToScheduleData.keySet()) {
            WorkOrder_CandidatesSelectorData candidate = new WorkOrder_CandidatesSelectorData();

            
            if (stmMap.get(srId) != NULL) {
            	candidate.PrimaryServiceTerritoryName = ((ServiceTerritoryMember)stmMap.get(srId)).ServiceTerritory.Name;
                
                //Get Service Resource's address from home base
                Address CandidateAddress = ((ServiceTerritoryMember)stmMap.get(srId)).Address;
                Decimal Distance = SAAddress.getDistance(CandidateAddress, 'mi');
                candidate.Distance = Distance.SetScale(2);

                candidate.ServiceResource = srMap.get(srId);
                candidate.ResourceId = srId;
                candidate.Name = srMap.get(srId).Name;
                candidate.Email = srMap.get(srId).Email__c;
                candidate.PhoneNumber = srMap.get(srId).Phone_Number__c;
                candidate.WeeklyActivityCount = srMap.get(srId).Weekly_Activity_Count__c;
                candidate.MonthlyFittingCount = integer.valueOf(srMap.get(srId).Monthly_Fitting_Count__c);
                candidate.PrimaryLanguage = srMap.get(srId).Primary_Language__c;
                candidate.SecondaryLanguages = srMap.get(srId).Secondary_Languages__c;
               if(srMap.get(srId).Has_Monitor__c)
               {
                   candidate.HasMonitor='Yes';
               }
                else
                {
                    candidate.HasMonitor='No';
                }
                candidate.AgeOfOldestMonitor=integer.valueOf(srMap.get(srId).Age_of_Oldest_Monitor__c);
                candidate.ResourceLink       = '/' + srId;
                
            }
            candidate.Grade = results.ResourceIDToScheduleData.get(srId).SchedulingOptions[0].Grade.IntValue();
            candidate.Start = results.ResourceIDToScheduleData.get(srId).SchedulingOptions[0].Interval.Start;
            candidate.Finish = (saList[0].DurationType == 'Minutes' ? candidate.Start.addMinutes(saList[0].Duration.intValue()) : candidate.Start.addHours(saList[0].Duration.intValue()));
    
           /*  String strThisso = JSON.serialize(String.valueOf(results.ResourceIDToScheduleData.get(srId).SchedulingOptions[0]));
            candidate.TravelFrom = strThisso.indexOf('TravelFromAfterSchedule=');
            candidate.TravelTo = strThisso.indexOf('TravelToAfterSchedule='); */
            candidates.Add(candidate);
        }
        return candidates;
    }
  
}
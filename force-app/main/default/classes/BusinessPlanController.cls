public without sharing class BusinessPlanController {
    public BusinessPlanWrapper businessPlanWrapper {get;set;}
    public Business_Plan__c businessPlanRecord;

    public BusinessPlanController(ApexPages.StandardController controller) {
        businessPlanRecord = (Business_Plan__c)controller.getRecord();
        getBusinessPlanModel(businessPlanRecord.Id);
    }

    
    /* This method is bind wrapper for business plan record*/
    public void getBusinessPlanModel(String businessPlanRecordId) {
         
        /* This query is reterive the data of Sales_Strategy, Targets_and_Tactics, Measurable_Outcomes & Business Plan record based on given basiness plan record id.*/
        List<Sales_Strategy__c> salesStrategy = [SELECT Id, 
            Name, 
            Priority__c, 
            Strategy__c, 
            Business_Plan__c, 
            Business_Plan__r.Name, 
            Business_Plan__r.Owner.Name, 
            Business_Plan__r.Business_Plan_Timeframe__c, 
            Business_Plan__r.CT_Account_Group__c,
            Business_Plan__r.Overall_goal_for_the_plan__c, 
            Action_Plan__c,
                (SELECT Id, 
                    Name, 
                    Contact__r.Name, 
                    Contact__r.Account.Name, 
                    Facility__r.Name,
                    Department__r.Department_Text__c,
                    Target__c, 
                    Action_Plan__c, 
                    Sales_Strategy__c, 
                    Target_Type__c, 
                    Business_Plan__c, 
                    Type__c, 
                    Priority__c, 
                    CT_Provider_Group__r.Name,
                    CT_Account_Group__r.Name
                FROM Targets_and_Tactics__r),
                (SELECT Id, 
                    Notes__c, 
                    Measurement_Method__c, 
                    Goal_Desired_Outcome__c, 
                    Progress_Status__c, 
                    Sales_Strategy__c, 
                    Business_Plan__c 
                FROM Measurable_Outcomes__r)
        FROM Sales_Strategy__c 
        WHERE Business_Plan__c =: businessPlanRecordId
        ];
        
        List<ContentDocumentLink> bp = [
        	SELECT Id, contentDocument.LatestPublishedVersion.VersionData
              FROM ContentDocumentLink
             WHERE LinkedEntityId = :businessPlanRecordId
               AND ContentDocument.FileType = 'SNOTE'
        ];
        
        /* This query is reterive the personal developement record based on given business plan record id */
        List<Personal_Development__c> personalDevelopment = [SELECT Id, 
            Focus_Area__c, 
            Planned_Activities__c, 
            Progress_Tracking_Plan_Milestone__c 
        FROM Personal_Development__c 
        WHERE Business_Plan__c = : businessPlanRecordId];
    	List<Target_and_Tactic__c> tactics = [SELECT Id, 
                Target_Type__c,
                (SELECT Id, 
                    Subject, 
                    Type__c, 
                    Description 
                FROM Activities__r)
              FROM Target_and_Tactic__c
             WHERE Business_Plan__c = :businessPlanRecordId
        ];

        /* All records are bind with businessPlan wrapper */
        businessPlanWrapper = new businessPlanWrapper();
        businessPlanWrapper.BusinessPlanSalesStrategy = getSalesStrategies(salesStrategy);
        businessPlanWrapper.BusinessPlanTargets = getTargets(salesStrategy);
        businessPlanWrapper.BusinessPlanTactics = getTactics(tactics);
        businessPlanWrapper.BusinessPlanMeasurableOutcomes = getMeasureableOutcomes(salesStrategy);
        businessPlanWrapper.BusinessPlanPersonalDevelopment = getProfessionalDevelopment(personalDevelopment);
        businessPlanWrapper.CurrentBusinessPlan = getCurrentRecord(salesStrategy);
        
        List<String> bpNotes = new List<String>();
        
        for(ContentDocumentLink note : bp){
            Blob temp = note.contentDocument.LatestPublishedVersion.VersionData;
            
            bpNotes.add(
            	temp.toString()
            );
        }
        
        businessPlanWrapper.Notes = bpNotes;
    }

    /* This method is bind wrapper for business plan record*/
    public BusinessPlan getCurrentRecord(List<Sales_Strategy__c> salesStrategy) {
        BusinessPlan businessPlan = new BusinessPlan();
        if(salesStrategy.size() > 0 && salesStrategy[0].Business_Plan__c != null) {
            businessPlan.BusinessPlanName = salesStrategy[0].Business_Plan__r.Name;
            businessPlan.OverallGoalForPlan = salesStrategy[0].Business_Plan__r.Overall_goal_for_the_plan__c;
            businessPlan.BusinessPlanOwner = salesStrategy[0].Business_Plan__r.Owner.Name;
            businessPlan.BusinessPlanTimeFrame = salesStrategy[0].Business_Plan__r.Business_Plan_Timeframe__c;
        }
        return businessPlan;
    }

    /* This method is build wrapper for sales strategy records */
    public List<BusinessPlanSalesStrategy> getSalesStrategies(List<Sales_Strategy__c> salesStrategy) {
        List<BusinessPlanSalesStrategy> salesStrategyWrapList = new List<BusinessPlanSalesStrategy>();
        for(Sales_Strategy__c salesStr: salesStrategy) {
            BusinessPlanSalesStrategy salesStrategyWrap = new BusinessPlanSalesStrategy();
            salesStrategyWrap.StrategyName = salesStr.Strategy__c;
            salesStrategyWrap.StrategyActionPlan = salesStr.Action_Plan__c;
            salesStrategyWrap.StrategyRank = salesStr.Priority__c;
            salesStrategyWrapList.add(salesStrategyWrap);
        }
        return salesStrategyWrapList;
    }

    /* This method is build wrapper for Target records */
    public List<BusinessPlanTargets> getTargets(List<Sales_Strategy__c> salesStrategy) {
        List<BusinessPlanTargets> targetsWrapList = new List<BusinessPlanTargets>();
        for(Sales_Strategy__c salesStr: salesStrategy) {
            for(Target_and_Tactic__c targetTactics : salesStr.Targets_and_Tactics__r) {
                    BusinessPlanTargets target = new BusinessPlanTargets();
                    target.TargetName = getTargetName(targetTactics);
                    target.TypeOfTarget = targetTactics.Target_Type__c;
                    target.ActionPlan = targetTactics.Action_Plan__c;
                    target.TargetRank = targetTactics.Priority__c;
                    targetsWrapList.add(target); 
            }
        }
        return targetsWrapList;
    }
    
    private static String getTargetName(Target_and_Tactic__c target){

        String targetName;
        List<String> targetNames = new List<String>();
        if(target.Contact__c!=null){
            targetNames.add(target.Contact__r.Name);
        }
        
        if(target.CT_Provider_Group__c!=null){
            targetNames.add(target.CT_Provider_Group__r.Name);
        }
        
        if(target.Facility__c!=null){
            targetNames.add(target.Facility__r.Name);
        }
        
        if(target.CT_Account_Group__c!=null){
            targetNames.add(target.CT_Account_Group__r.Name);
        }
        
        if(target.Department__c!=null){
            targetNames.add(target.Department__r.Department_Text__c);
        }
        System.debug(targetNames);
        targetName = targetNames.isEmpty() ? '' : String.join(targetNames,', ').removeEnd(', ');
        return targetName; 
    }
    /* This method is build wrapper for Tactic records */
    public List<BusinessPlanTactics> getTactics(List<Target_and_Tactic__c> targets) {
        List<BusinessPlanTactics> tacticsWrapList = new List<BusinessPlanTactics>();
        Set<Id> setOfTacticIds = new Set<Id>();
        for(Target_and_Tactic__c target: targets) {
            for(sObject tactic : target.Activities__r) {
                BusinessPlanTactics tactics = new BusinessPlanTactics();
                tactics.TargetGroup = target.Target_Type__c;
                tactics.TypeOfTactic = (String)tactic.get('Type__c');
                tactics.TacticalPlan = (String)tactic.get('Description');
                tacticsWrapList.add(tactics);
            }
        }
        return tacticsWrapList;
    }

    /* This method is build wrapper for Measureable Outcomes records */
    public List<BusinessPlanMeasurableOutcomes> getMeasureableOutcomes(List<Sales_Strategy__c> salesStrategy) {
        List<BusinessPlanMeasurableOutcomes> measurableOutcomesWrapList = new List<BusinessPlanMeasurableOutcomes>();
        for(Sales_Strategy__c salesStr: salesStrategy) {
            for(Measurable_Outcome__c measurableOutCome : salesStr.Measurable_Outcomes__r) {
                BusinessPlanMeasurableOutcomes measurableOutComeWrap = new BusinessPlanMeasurableOutcomes();
                measurableOutComeWrap.MeasurementMethod = measurableOutCome.Measurement_Method__c;
                measurableOutComeWrap.GoalDesiredOutCome = measurableOutCome.Goal_Desired_Outcome__c;
                measurableOutComeWrap.ProgressStatus = measurableOutCome.Progress_Status__c;
                measurableOutComeWrap.ProgressNotes = measurableOutCome.Notes__c;
                measurableOutcomesWrapList.add(measurableOutComeWrap);
            }
        }
        return measurableOutcomesWrapList;
    }

    /* This method is build wrapper for Professional Development records */
    public List<BusinessPlanPersonalDevelopment> getProfessionalDevelopment(List<Personal_Development__c> personalDevelopment) {
        List<BusinessPlanPersonalDevelopment> professionalDevelopmentWrapList = new List<BusinessPlanPersonalDevelopment>();
        for(Personal_Development__c personalDevelop : personalDevelopment) {
            BusinessPlanPersonalDevelopment personalDevelopmentWrap = new BusinessPlanPersonalDevelopment();
            personalDevelopmentWrap.FocusArea = personalDevelop.Focus_Area__c;
            personalDevelopmentWrap.PlannedActivities = personalDevelop.Planned_Activities__c;
            personalDevelopmentWrap.ProgressTrackingPlan = personalDevelop.Progress_Tracking_Plan_Milestone__c;
            professionalDevelopmentWrapList.add(personalDevelopmentWrap);
        }
        return professionalDevelopmentWrapList;
    }

    /* BusinessPlan wrapper build for all child wrapper bind on it */
    public class BusinessPlanWrapper{
       public BusinessPlan CurrentBusinessPlan { get; set; }
       public List<BusinessPlanSalesStrategy> BusinessPlanSalesStrategy { get; set; }
       public List<BusinessPlanTactics> BusinessPlanTactics { get; set; }
       public List<BusinessPlanTargets> BusinessPlanTargets { get; set; }
       public List<BusinessPlanMeasurableOutcomes> BusinessPlanMeasurableOutcomes { get; set; }
       public List<BusinessPlanPersonalDevelopment> BusinessPlanPersonalDevelopment { get; set; }
        public List<String> Notes {get;set;}
    }

    /* BusinessPlanWrapper wrapper build for Current record or business plan record */
    public Class BusinessPlan {
        public String BusinessPlanName{ get; set; }
        public String OverallGoalForPlan{ get; set; }
        public String BusinessPlanOwner{ get; set; }
        public String BusinessPlanTimeFrame{ get; set; }
    }

    /* BusinessPlanSalesStrategy wrapper build for sales strategy records */
    public Class BusinessPlanSalesStrategy {
        public String StrategyName { get; set; }
        public String StrategyActionPlan { get; set; }
        public String StrategyRank { get; set; }
    }

    /* BusinessPlanTactics wrapper build for tactics records */
    public Class BusinessPlanTactics {
        public String TargetGroup { get; set; }
        public String TypeOfTactic { get; set; }
        public String TacticalPlan { get; set; }
    }

    /* BusinessPlanTargets wrapper build for targets records */
    public Class BusinessPlanTargets {
        public String TargetName { get; set; }
        public String TypeOfTarget { get; set; }
        public String ActionPlan { get; set; }
        public String TargetRank { get; set; }
    }
    

    /* BusinessPlanMeasurableOutcomes wrapper build for measurable outcomes records */
    public Class BusinessPlanMeasurableOutcomes {
        public String MeasurementMethod { get; set; }
        public String GoalDesiredOutCome { get; set; }
        public String ProgressStatus { get; set; }
        public String ProgressNotes { get; set; }
    }

    /* BusinessPlanPersonalDevelopment wrapper build for personal development records */
    public Class BusinessPlanPersonalDevelopment {
        public String FocusArea { get; set; }
        public String PlannedActivities { get; set; }
        public String ProgressTrackingPlan { get; set; }
    }
}
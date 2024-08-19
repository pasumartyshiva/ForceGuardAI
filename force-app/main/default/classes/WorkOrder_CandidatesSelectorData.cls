public class WorkOrder_CandidatesSelectorData {

    @AuraEnabled public ServiceResource ServiceResource {get; set;}
    @AuraEnabled public String PrimaryServiceTerritoryName {get; set;}
    @AuraEnabled public Integer Grade {get; set;}
    @AuraEnabled public Datetime Start {get; set;}
    @AuraEnabled public Datetime Finish {get; set;}
    @AuraEnabled public Integer TravelFrom {get; set;}
    @AuraEnabled public Integer TravelTo {get; set;}
    @AuraEnabled public Double Distance {get; set;}
    @AuraEnabled public String ResourceId {get;set;}
    @AuraEnabled public String Name {get;set;}
    @AuraEnabled public String Email {get;set;}
    @AuraEnabled public String PhoneNumber {get;set;}
    @AuraEnabled public String ResourceLink {get;set;}
    @AuraEnabled public Decimal WeeklyActivityCount {get;set;}
    @AuraEnabled public Integer MonthlyFittingCount {get;set;}
    @AuraEnabled public String PrimaryLanguage {get;set;}
    @AuraEnabled public String SecondaryLanguages {get;set;}
    @AuraEnabled public String HasMonitor {get;set;}
    @AuraEnabled public Integer AgeOfOldestMonitor {get;set;}
    
   

}
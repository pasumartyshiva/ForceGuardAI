public with sharing class visitActivityList {
    
    @AuraEnabled(cacheable=true)
    public static List<DataTableWrapper> getVisitList(String AccountId) {
        String queryString = 'SELECT Id, Name, Activity_Date__c, Partner_Owner__c, Activity__c, Stryker_Blitz__c, Notes__c,Sales_Channel__c FROM Visit_Activity__c ';
        String whereClause = 'Where Account__c = \'' + AccountId + '\' ORDER BY Activity_Date__c DESC';
        queryString = queryString + whereClause;
        System.debug('# queryString = '+queryString);
        List<Visit_Activity__c> listVisit = Database.query(queryString);
        Integer visitCount = listVisit.size();
        System.debug('# visitCount = '+ string.valueof(visitCount));
        List<DataTableWrapper> response = new List<DataTableWrapper>();
        for(Visit_Activity__c aListVisit : listVisit){
            DataTableWrapper obj = new DataTableWrapper();
            obj.visitId = aListVisit.Id;
            obj.visitUrl = '/'+aListVisit.Id;
            obj.visitName = aListVisit.Name;
            //obj.visitRecordType = aListVisit.RecordType.Name;
            obj.visitDate = aListVisit.Activity_Date__c;
            obj.partnerOwner = aListVisit.Partner_Owner__c;
            obj.activity = aListVisit.Activity__c;
            obj.strykerBlitz = aListVisit.Stryker_Blitz__c;
			obj.notes = aListVisit.Notes__c;
            obj.salesChannel=aListVisit.Sales_Channel__c;
            response.add(obj);
            System.debug('# '+aListVisit.Id+':'+aListVisit.Name+':'+aListVisit.Partner_Owner__c);
            System.debug('# '+obj.visitId+':'+obj.visitName+':'+obj.partnerOwner);
        }
        return response;
    }
   
    public class DataTableWrapper {
        @AuraEnabled
        public Id visitId {get;set;}
        @AuraEnabled
        public String visitUrl {get;set;}
        @AuraEnabled
        public String visitName {get;set;}
        @AuraEnabled
        public Date visitDate {get;set;}
		@AuraEnabled
        public String partnerOwner {get;set;}
        @AuraEnabled
        public String activity {get;set;}
        @AuraEnabled
        public String strykerBlitz {get;set;}
        @AuraEnabled
        public String notes {get;set;}
        @AuraEnabled
        public String salesChannel {get;set;}
    }    
}
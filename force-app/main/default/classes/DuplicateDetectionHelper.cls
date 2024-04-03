public without sharing class DuplicateDetectionHelper {
    @AuraEnabled
    public static List<DuplicateContact> getDuplicateContactsWithNames(List<Id> contactIds){
        List<DuplicateContact> wrappedDuplicates = new List<DuplicateContact>();
        List<Contact> duplicateMatches = [SELECT Id, 
            Name 
        FROM Contact 
        WHERE Id IN :contactIds];

        for(Contact duplicate : duplicateMatches){
            wrappedDuplicates.add(new DuplicateContact(duplicate));
        }

        return wrappedDuplicates; 
    }


    public class DuplicateContact {
        @AuraEnabled
		public String relativeURL;
        @AuraEnabled
		public String name;

        public DuplicateContact(Contact duplicate){
            this.relativeURL = '/' + duplicate.Id;
            this.name = duplicate.Name; 
        }
	}
}
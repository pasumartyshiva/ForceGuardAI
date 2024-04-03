@isTest
public class OpportunityContactRoleTriggerHelperTest {
    public static User user ;
    @TestSetup
    private static void setupTestData() {
        user = TestUtils.prepareUsers(Constants.Profile.NAME_SYSTEM_ADMINISTRATOR, 1)[0];
        insert user;
        
        System.runAs(user) {
            prepareData();
        }
    }
    
    private static void prepareData() {
        List<Opportunity> opps = TestUtils.prepareOpportunities(1);
        insert opps;
        List<Account> accs = TestUtils.prepareAccounts(1);
        insert accs;
        List<Contact> contactRecord = TestUtils.prepareContacts(accs[0].Id , 1);
        insert contactRecord;
        
    }
    
    @IsTest
    static void shouldCreateNewAndUpdateLastStageTrackingWhenStageIsChanged() {
        setupTestData();
        System.runAs(user) {
            try {
                List<Contact> conRecord = [SELECT Id from Contact];    
                List<Opportunity> oppRecord = [SELECT Id from Opportunity];    
               
            } catch(Exception ex) {
                Assert.areNotEqual(null, ex.getMessage() , 'it must be throw errro');
            }
            
        }
    }
}
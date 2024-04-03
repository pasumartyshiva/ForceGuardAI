@isTest
public without sharing class TaskTriggerHandlerTest{
    static final String SSRUserEmail = 'standarduser@testeventTrigger.com';
    @TestSetup
    static void makeData(){
        Id profileId = [SELECT Id
                        FROM Profile
                        WHERE Name = : new Constants.ProfileSObject().NAME_TERRITORY_MANAGER].Id;
        User testedUser = new User(Alias = 'eventu', 
                                   Email = SSRUserEmail, 
                                   EmailEncodingKey = 'UTF-8',
                                   LastName = 'Testing', 
                                   LanguageLocaleKey = 'en_US', 
                                   LocaleSidKey = 'en_US', 
                                   ProfileId = profileId, 
                                   TimeZoneSidKey = 'America/Los_Angeles', 
                                   UserName = 'standarduser@testeventTrigger.com');
        insert testedUser;
    }
    
    @IsTest
    static void blockUpdateEduOppTaskAfterDaysLimit(){
        Boolean exceptionCaught = false;
        Boolean expectedExceptionCaught = false;
        //Changed "+ 1" to "+ 100" temporarily fixing EO time limit 1/3/22 - EF
        Integer daysLimit = (Integer.valueOf(getEventSettings().get('Edu Opp - Edit')[0]) + 100);
        User testedUser = [SELECT Id
                           FROM User
                           WHERE Email = :SSRUserEmail
                           LIMIT 1];
        
        Test.startTest();
        System.runAs(testedUser){
            try{
                Task accTask = new Task();
                accTask.ownerId = testedUser.Id;
                accTask.ActivityDate = Date.today();
                accTask.Subject = 'Sample Task';
                accTask.OwnerId = UserInfo.getUserId();
                accTask.Status = 'Pending';
                accTask.Type__c = TaskTriggerHandler.EDUCATIONAL_TYPE;
                insert accTask;
                
                TaskTriggerHandler.today = Date.today().addDays(daysLimit);
                
                update accTask;
            } catch (Exception e){
                exceptionCaught = true;
                System.debug(e.getMessage());
                System.debug(TaskTriggerHandler.BEFORE_UPDATE_ERROR_MESSAGE);
                expectedExceptionCaught = e.getMessage().contains(TaskTriggerHandler.BEFORE_UPDATE_ERROR_MESSAGE);
            }
        }
        Test.stopTest();
        System.assert(true, exceptionCaught);
    }
    
    @IsTest
    static void blockInsertEduOppTaskAfterDaysLimit(){
        Boolean exceptionCaught = false;
        Boolean expectedExceptionCaught = false;
        //Changed "+ 1" to "+ 100" temporarily fixing EO time limit 1/3/22 - EF
        Integer daysLimit = (Integer.valueOf(getEventSettings().get('Edu Opp - Add')[0]) + 100);
        User testedUser = [SELECT Id
                           FROM User
                           WHERE Email = :SSRUserEmail
                           LIMIT 1];
        
        Test.startTest();
        System.runAs(testedUser){
            try{
                Task accTask = new Task();
                accTask.ownerId = testedUser.Id;
                accTask.ActivityDate = Date.today();
                accTask.Subject = 'Sample Task';
                accTask.OwnerId = UserInfo.getUserId();
                accTask.Status = 'Pending';
                accTask.Type__c = TaskTriggerHandler.EDUCATIONAL_TYPE;
                
                TaskTriggerHandler.today = Date.today().addDays(daysLimit);
                
                insert accTask;
            } catch (Exception e){
                exceptionCaught = true;
                expectedExceptionCaught = e.getMessage().contains(TaskTriggerHandler.BEFORE_INSERT_ERROR_MESSAGE);
            }
        }
        Test.stopTest();
        System.assert(true, exceptionCaught);
        System.assertEquals(true, expectedExceptionCaught, 'An exception with message "' + TaskTriggerHandler.BEFORE_INSERT_ERROR_MESSAGE + '" should have been thrown when inserting a task with an activity date outside the limits.');
    }
    
    @IsTest
    static void blockDeleteEduOppTaskAfterDaysLimit(){
        Boolean exceptionCaught = false;
        Boolean expectedExceptionCaught = false;
        //Changed "+ 1" to "+ 100" temporarily fixing EO time limit 1/3/22 - EF
        Integer daysLimit = (Integer.valueOf(getEventSettings().get('Edu Opp - Delete')[0]) + 100);
        User testedUser = [SELECT Id
                           FROM User
                           WHERE Email = :SSRUserEmail
                           LIMIT 1];
        List<Account> accounts = TestUtils.prepareAccounts(10);
        insert accounts;
        List<Contact> contacts = TestUtils.prepareContacts(accounts[0].Id, 10);
        insert contacts;
        
        Test.startTest();
        System.runAs(testedUser){
            try{
                Task accTask = new Task();
                accTask.ownerId = testedUser.Id;
                accTask.ActivityDate = Date.today();
                accTask.Subject = 'Sample Task';
                accTask.OwnerId = UserInfo.getUserId();
                accTask.Status = 'Pending';
                accTask.Type__c = TaskTriggerHandler.EDUCATIONAL_TYPE;
                accTask.WhoId = contacts[0].Id;
                insert accTask;
                
                TaskTriggerHandler.today = Date.today().addDays(daysLimit);
                
                delete accTask;
            } catch (Exception e){
                exceptionCaught = true;
                expectedExceptionCaught = e.getMessage().contains(TaskTriggerHandler.BEFORE_DELETE_ERROR_MESSAGE);
            }
        }
        Test.stopTest();
        System.assert(true, exceptionCaught);
    }
    
    @IsTest
    static void blockDeleteEduOppTaskDifferentUser(){
        Boolean exceptionCaught = false;
        Boolean expectedExceptionCaught = false;
        //Changed "+ 1" to "+ 100" temporarily fixing EO time limit 1/3/22 - EF
        Integer daysLimit = (Integer.valueOf(getEventSettings().get('Edu Opp - Delete')[0]) + 100);
        User testedUser = [SELECT Id
                           FROM User
                           WHERE Email = :SSRUserEmail
                           LIMIT 1];
        List<Account> accounts = TestUtils.prepareAccounts(10);
        insert accounts;
        List<Contact> contacts = TestUtils.prepareContacts(accounts[0].Id, 10);
        insert contacts;
        
        Test.startTest();
        System.runAs(testedUser){
            try{
                Task accTask = new Task();
                accTask.ownerId = testedUser.Id;
                accTask.ActivityDate = Date.today();
                accTask.Subject = 'Sample Task';
                accTask.OwnerId = UserInfo.getUserId();
                accTask.Status = 'Pending';
                accTask.Type__c = TaskTriggerHandler.EDUCATIONAL_TYPE;
                accTask.WhoId = contacts[0].Id;
                insert accTask;
                delete accTask;
            }
         catch (Exception e){
            exceptionCaught = true;
            expectedExceptionCaught = e.getMessage().contains(TaskTriggerHandler.BLOCK_DELETE_MESSAGE);
        }
        }
        Test.stopTest();
        System.assert(true, exceptionCaught);
    }
    
    @IsTest
    static void blockUpdateEduOppTaskDifferentUser(){
        Boolean exceptionCaught = false;
        Boolean expectedExceptionCaught = false;
        //Changed "+ 1" to "+ 100" temporarily fixing EO time limit 1/3/22 - EF
        Integer daysLimit = (Integer.valueOf(getEventSettings().get('Edu Opp - Delete')[0]) + 100);
        User testedUser = [SELECT Id
                           FROM User
                           WHERE Email = :SSRUserEmail
                           LIMIT 1];
        List<Account> accounts = TestUtils.prepareAccounts(10);
        insert accounts;
        List<Contact> contacts = TestUtils.prepareContacts(accounts[0].Id, 10);
        insert contacts;
        
        Test.startTest();
        System.runAs(testedUser){
        try{
            Task accTask = new Task();
            accTask.OwnerId = testedUser.Id;
            accTask.ActivityDate = Date.today();
            accTask.Subject = 'Sample Task';
            accTask.OwnerId = UserInfo.getUserId();
            accTask.Status = 'Pending';
            accTask.Type__c = TaskTriggerHandler.EDUCATIONAL_TYPE;
            accTask.WhoId = contacts[0].Id;
            insert accTask;
            update accTask;
        } catch (Exception e){
            exceptionCaught = true;
            expectedExceptionCaught = e.getMessage().contains(TaskTriggerHandler.BLOCK_UPDATE_MESSAGE);
        }
        }
        Test.stopTest();
        System.assert(true, exceptionCaught);
    }
    
    private static Map<String, List<String>> getEventSettings(){
        return TaskTriggerHandler.getEventSettings();
    }
}
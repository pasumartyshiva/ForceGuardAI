@IsTest
public class BrightreeEventsCreatorATDImpl_Test {
    
    @TestSetup
    static void makeData(){
        Test.startTest();
        XTest_BrightreeEventsDataCreator.createTestData();
        Test.stopTest();
        XTest_BrightreeEventsDataCreator.createTestCaseDate([SELECT Id FROM Case], [SELECT Id FROM Account]);
    }

    @IsTest
    static void prepareEvents_Test(){
        List<Case> cases = [SELECT AccountId, LastModifiedById, remove_orverride_ATD__c, MO_Start_Date__c,
            Date_the_Doctor_Signed__c, Estimated_Length_Of_Need__c, Second_Use__c, Service_Type__c, WIP_State__c,
            PAP_Percentage_Approved__c, Dispensing_Decision__c, Date_of_Signed_Face_To_Face_Encounter__c,
            Department__c, Pricing_Option__c, Integration_Authorization_Required__c
        FROM Case];
        Test.startTest();
        List<SalesforceUpdates__e> result = (new BrightreeEventsCreatorATDImpl()).prepareEvents(cases);
        Test.stopTest();
        Assert.isTrue(result.size() > 0, 'There should be at least one event in the result');
        Case createdCase = cases.get(0);
        Assert.isTrue(result.get(0).External_Ids__c?.contains('12345'), 'External_Ids__c doesn\'t match the expected value');
        Assert.areEqual('Case', result.get(0).Object_Type__c, 'Object_Type__c doesn\'t match the expected value');
        Assert.isNotNull(result.get(0).Event_Type__c, 'Event_Type__c should not be null');
        Assert.areEqual(createdCase.Id, result.get(0).RecordId__c, 'RecordId__c doesn\'t match the expected value');
        Assert.areEqual(createdCase.LastModifiedById, result.get(0).LastModifiedByID__c, 'LastModifiedByID__c doesn\'t match the expected value');
        Assert.isTrue(result.get(0).ChangedFields__c.contains(createdCase.AccountId), 'ChangedFields__c doesn\'t match the expected value');
        Assert.isTrue(result.get(0).BT_Notes__c.contains(createdCase.Id), 'BT_Notes__c doesn\'t match the expected value');
        
    }

}
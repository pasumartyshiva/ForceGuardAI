@isTest
public class DeviceComplianceTriggerHandlerTest {
    
    @isTest
    static void testUpdatePatientRecordId() {
        Id lifevestRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('LifeVest CCR').getRecordTypeId();
        Id cdxRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('CDx CCR').getRecordTypeId();
        Account acc = new Account();
        acc.Name = 'Test Patient';
        insert acc;
        // Create Asset records
        Asset asset1 = new Asset(
            Name = 'Asset 1',
            SerialNumber = 'SN12345',
            Status = 'Active',
            AccountId = acc.Id
        );
        Asset asset2 = new Asset(
            Name = 'Asset 2',
            SerialNumber = 'SN67890',
            Status = 'RMA Open',
            AccountId = acc.Id
        );
        insert new List<Asset>{ asset1, asset2 };
        
        // Create Case records
        Case case1 = new Case(
            RecordTypeId = lifevestRecordTypeId,
            AccountId = acc.Id
        );
        Case case2 = new Case(
            RecordTypeId = cdxRecordTypeId,
            AccountId = acc.Id
        );
        insert new List<Case>{ case1, case2 };
        
        // Create Problem_Code__c records (assuming it is a custom object)
        Problem_Code__c problemCode = new Problem_Code__c(
            Name = 'Tech Courtesy Call XYZ',
            Case__c = case1.Id
        );
        insert problemCode;
        
        // Create Device_Compliance__c records
        Device_Compliance__c compliance1 = new Device_Compliance__c(
            SerialNumber__c = 'SN12345'
        );
        Device_Compliance__c compliance2 = new Device_Compliance__c(
            SerialNumber__c = 'SN67890'
        );
        insert new List<Device_Compliance__c>{ compliance1, compliance2 };
        
        // Call the method to be tested
        Test.startTest();
        DeviceComplianceTriggerHandler.updatePatientRecordId(new List<Device_Compliance__c>{ compliance1, compliance2 });
        Test.stopTest();
        
        // Verify the results
        compliance1 = [SELECT Patient_Record_Id__c, Case_Id__c FROM Device_Compliance__c WHERE Id = :compliance1.Id];
        compliance2 = [SELECT Patient_Record_Id__c, Case_Id__c FROM Device_Compliance__c WHERE Id = :compliance2.Id];
        System.assertEquals(case1.Id, compliance2.Case_Id__c, 'Case Id for compliance2 should be set correctly.');
    }
}
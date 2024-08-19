@isTest
public class OutOfCompliancePatientsBatchTest {

    @isTest
    static void testBatchExecution() {
        // Setup test data
        Id lifevestRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('LifeVest CCR').getRecordTypeId();
        Id cdxRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('CDx CCR').getRecordTypeId();
        Id lvOwnerId = [SELECT Id FROM Group WHERE Type='Queue' AND Name='LV Patient Outreach Team Queue'].Id;
        Id cdxOwnerId = [SELECT Id FROM Group WHERE Type='Queue' AND Name='CDx Patient Outreach Team Queue'].Id;
        
        // Create CodeSet records
        CodeSet noDownloadCode = new CodeSet(Name='Tech Courtesy Call - No Download', IsActive=true, CodeDescription='No Download Issue', Code='ND');
        CodeSet wearTimeCode = new CodeSet(Name='Tech Courtesy Call - Wear Time', IsActive=true, CodeDescription='Wear Time Issue', Code='WT');
        insert new List<CodeSet>{ noDownloadCode, wearTimeCode };

        //Create Patient Reecord
        Account acc = new Account();
        acc.name = 'Test Patient';
        insert acc;
        
        // Create Device_Compliance__c records
        Device_Compliance__c compliance1 = new Device_Compliance__c(
            Status__c = 'New',
            Patient_Record_Id__c = acc.Id,
            SerialNumber__c = '123456789',
            Service_Type__c = 'LV',
            Case_Id__c = null,
            Compliance_Reason__c = 'Wear Time Issue'
        );
        Device_Compliance__c compliance2 = new Device_Compliance__c(
            Status__c = 'New',
            Patient_Record_Id__c = acc.Id,
            SerialNumber__c = '987654321',
            Service_Type__c = 'CDx',
            Case_Id__c = null,
            Compliance_Reason__c = 'Download Issue'
        );
        insert new List<Device_Compliance__c>{ compliance1, compliance2 };

        // Create Cases to be updated
        Case case1 = new Case(
            RecordTypeId = lifevestRecordTypeId,
            OwnerId = lvOwnerId,
            Origin = 'Device Data',
            AccountId = acc.Id,
            Urgency__c = 'Normal | Non-critical service codes',
            Date_of_Occurrence__c = System.today()
        );
        Case case2 = new Case(
            RecordTypeId = cdxRecordTypeId,
            OwnerId = cdxOwnerId,
            Origin = 'Device Data',
            AccountId = acc.Id,
            Urgency__c = 'Normal | Non-critical service codes',
            Date_of_Occurrence__c = System.today()
        );
        insert new List<Case>{ case1, case2 };

        // Execute the batch job
        Test.startTest();
        Database.executeBatch(new OutOfCompliancePatientsBatch());
        Test.stopTest();

        // Verify results
        List<Device_Compliance__c> updatedCompliances = [SELECT Id, Status__c FROM Device_Compliance__c WHERE Id IN :new List<Id>{compliance1.Id, compliance2.Id}];
        List<Case> cases = [SELECT Id, Comments FROM Case WHERE Id IN :new List<Id>{case1.Id, case2.Id}];
        List<Problem_Code__c> problemCodes = [SELECT Id, Problem_Code__c FROM Problem_Code__c WHERE Case__c IN :new List<Id>{case1.Id, case2.Id}];

        // Check that Device_Compliance__c statuses were updated
        System.assertEquals('Processed', updatedCompliances[0].Status__c, 'Compliance 1 should be processed');
        System.assertEquals('Processed', updatedCompliances[1].Status__c, 'Compliance 2 should be processed');
    }

    @isTest
    static void testScheduling() {
        Test.startTest();
        String jobId = System.schedule('OutOfCompliancePatientsBatch at 5 AM', '0 0 5 * * ?', new OutOfCompliancePatientsBatch());
        Test.stopTest();
    }
}
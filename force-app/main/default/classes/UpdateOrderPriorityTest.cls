@isTest
public class UpdateOrderPriorityTest {
    
    @testSetup static void setup() {
        Id lvQueueId = [Select Id from group where type='queue' and developername = 'LV_Dispensing_Queue']?.Id;
        Id orderRecId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Order').getRecordTypeId();
        Case cs = new Case();
        cs.RecordTypeId = orderRecId;
        cs.Service_Type__c = 'LifeVest';
        cs.Status = 'New';
        cs.OwnerId = lvQueueId;
        insert cs;
    }
    
    @isTest
    public static void testUpdateOrderPriority(){
        Test.startTest();
        UpdateOrderPriority u = new UpdateOrderPriority();
        Database.ExecuteBatch(u);
        System.schedule('UpdateOrderPriority',  '0 00 * * * ?', new UpdateOrderPriority());
        List<Case> orders = [Select Id,Order_Priority__c from Case];
        System.assertEquals(1, orders.size(), 'Order Priority is not updated on Order');
        Test.stopTest();
    }
    
}
public without sharing class updateWorkOrderToAgreementReceived {
    
   public void updateWOStatus(List<ServiceReport> listOFSR)
   {
       List<ID> WOLIID= NEW List<ID>();
       for (ServiceReport SR:listOFSR )
       {
           if(SR.ParentId.ToString().Contains('1WL') && SR.IsSigned)
           {
               WOLIID.Add(SR.ParentId);
           }  
       }
       List<WorkOrderLineItem> listOfWOLI= [Select Id,Status,IsSigned__c, WorkOrderId,WorkOrder.Status,RecordType.DeveloperName from WorkOrderLineItem where id in :WOLIID];
       List<WorkOrder> WOtoUpdate= New list<WorkOrder>();
       List<WorkOrderLineItem> WOLItoUpdate= New list<WorkOrderLineItem>();
      //list<RecordType> RecordTypeAgreement= [Select Id from RecordType where SObjectType='WorkOrderLineItem' and DeveloperName='Patient_Agreement'];
       for(WorkOrderLineItem WOLI: listOfWOLI)
       {
            
           if(WOLI.RecordType.DeveloperName=='Patient_Agreement')
           {
               WorkOrder WO=WOLI.WorkOrder;
               WO.Status='Patient Agreement Received';
               WOtoUpdate.add(WO);
               WOLI.Status='Completed';
               WOLI.IsSigned__c=true;
               WOLItoUpdate.Add(WOLI);
           }
       }
       update(WOLItoUpdate);
       update(WOtoUpdate);
        // WorkOrder WO=[Select Id from WorkOrder where WorkOrderNumber='00000360'];
        //WO.Status='Patient Agreement Received';
        //Update WO; 
   }

}
public with sharing class BrightreeBillingHelper_CareAuth {

    public virtual class CareAuth extends caseWrapperClass.Payor {
        // public String aapayorLevel { get; set; }
        // public String aapayPercentField { get; set; }
    }
    public class FlowInput{
        @InvocableVariable public String recordId;
    }
    public class FlowOutput{
        @InvocableVariable public String recordId;
        @InvocableVariable public Boolean success;
        @InvocableVariable public String message;
    }

    @InvocableMethod(label='Send CareAuths to Billing' description='Send CareAuths to Billing')
    public static List<FlowOutput> sendCareAuthToBillingByFlow(List<FlowInput> input){

        List<String> careAuthsIds = new List<String>();
        for (FlowInput inputItem : input) {
            careAuthsIds.add(inputItem.recordId);
        }

        List<CarePreauth> careAuths = [
            SELECT 
                Id, 
                Name, 
                Start_Date_of_Authorization__c,
                End_Date_of_Authorization__c,
                Authorization_Reference_Number__c,
                Authorization_Outcome_Decision__c,
                LastModifiedbyId,
                Number_of_Units__c,
                Unit_of_Time_used__c,
                Order__c,
                MemberPlan.RelationshipToSubscriber,
                MemberPlan.Subscriber_First_Name__c,
                MemberPlan.Subscriber_Last_Name__c
            FROM CarePreauth
            WHERE Id IN :careAuthsIds
        ];

        List<FlowOutput> output = new List<FlowOutput>();
        for (CarePreauth careAuthRecord : careAuths) {
            FlowOutput outputRecord = sendCareAuthToBilling(careAuthRecord);
            output.add(outputRecord);
        }

        return output;
    }

    public static FlowOutput sendCareAuthToBilling(CarePreauth carePreauthRecord) {
        FlowOutput resultMap = new FlowOutput();
            resultMap.recordId = carePreauthRecord.Id;

        try {
            List<Case> caseList = BrightreeBillingHelper.getCaseList(new Set<Id>{carePreauthRecord.Order__c});

            BrightreeBillingHelper BTHelperInit = new BrightreeBillingHelper();
            BTHelperInit.BuildSendToBilling(caseList, new Map<Id, Case>(caseList));

            for(Id caseId : BTHelperInit.mapCaseIdCaseWrapper.keySet()) {
                caseWrapperClass objWrapper = BTHelperInit.mapCaseIdCaseWrapper.get(caseId);
                objWrapper.orderType = '2';
                
                for (caseWrapperClass.Payor objpayorsField : objWrapper.payorsField) {
                    objpayorsField.PAREffectiveDate         = carePreauthRecord?.Start_Date_of_Authorization__c;
                    objpayorsField.PARExpirationDate        = carePreauthRecord?.End_Date_of_Authorization__c;
                    objpayorsField.PARNumber                = carePreauthRecord?.Authorization_Reference_Number__c;
                    objpayorsField.PARDescriptionField      = carePreauthRecord?.Authorization_Outcome_Decision__c;
                    objpayorsField.LengthofNeed             = String.valueOf(carePreauthRecord.Number_of_Units__c);
                    objpayorsField.LengthofNeedUnits        = carePreauthRecord.Unit_of_Time_used__c;
                    
                    objpayorsField.RelationshipToSubscriber = String.valueOf(carePreauthRecord.MemberPlan.RelationshipToSubscriber);
                    objpayorsField.SubscriberFirstName      = String.valueOf(carePreauthRecord.MemberPlan.Subscriber_First_Name__c);
                    objpayorsField.SubscriberLastName       = String.valueOf(carePreauthRecord.MemberPlan.Subscriber_Last_Name__c);
                }
            }

            // BTHelperInit.globalEventType = 'ReAuth';
            BTHelperInit.globalEventClass = 'BrightreeBillingHelper_CareAuth';
            BTHelperInit.PublishSendToBilling();


            // Case orderToUpdate = carePreauthRecord.Order__r;
            // if (orderToUpdate.WIP_State__c != null) {
                
            // } else {
                
            // }

            // if (condition) {
                
            // }

            // // TODO: COMMENT ABOUT THIS;
            // CareAuth objpayorsField = new CareAuth();
            //     objpayorsField.PAREffectiveDate     = carePreauthRecord?.Start_Date_of_Authorization__c;
            //     objpayorsField.PARExpirationDate    = carePreauthRecord?.End_Date_of_Authorization__c;
            //     objpayorsField.PARNumber            = carePreauthRecord?.Authorization_Reference_Number__c;
            //     objpayorsField.PARDescriptionField  = carePreauthRecord?.Authorization_Outcome_Decision__c;
    
            // List<CareAuth> listWrapper = new List<CareAuth>();
            //     listWrapper.add(objpayorsField);
    
    
            // SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
            //     customEvent.Object_Type__c          = 'CarePreauth';
            //     customEvent.Event_Type__c           = 'Send to Billing'; 
            //     customEvent.RecordId__c             = carePreauthRecord.Id;
            //     customEvent.LastModifiedByID__c     = carePreauthRecord.LastModifiedbyId;
        
            // String jsonString = JSON.serialize(listWrapper);
            // customEvent.ChangedFields__c = jsonString.substring(1, jsonString.length() - 1);
    
            // PublishEvents(new List<SalesforceUpdates__e>{customEvent});
                resultMap.message = 'Care Auth Event Sent.';
                resultMap.success = true;
            return resultMap;
        } catch (Exception err) {
                resultMap.message = err.getMessage();
                resultMap.success = false;
            return resultMap;
        }
    }

    private static void PublishEvents(List<SalesforceUpdates__e> eventsToPublish) {
        if (eventsToPublish.isEmpty()) {
            return;
        }

        EventBus.publish(eventsToPublish);
        ErrorLogger.logError('Events' ,'Trigger', 'BrightreeBillingHelper_CareAuth' , 'sendCareAuthToBilling', '', JSON.serialize(eventsToPublish), null, eventsToPublish.get(0).RecordId__c);
    }

}
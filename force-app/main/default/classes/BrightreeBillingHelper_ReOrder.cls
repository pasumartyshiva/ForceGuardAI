public with sharing class BrightreeBillingHelper_ReOrder {
    @TestVisible private static final String CLASS_NAME = 'BrightreeBillingHelper_ReOrder';

    public static void onAfterUpdate(List<Case> newList, Map<Id, Case> oldMap) {
        Set<Id> reorderCaseIds = new Set<Id>();
        for (Case cas : newList) {
            if (isReorderCase(cas) && !isReorderCase(oldMap.get(cas.Id))) {
                reorderCaseIds.add(cas.Id);
            }
        }
        if (!reorderCaseIds.isEmpty()) sendReorderToBilling(reorderCaseIds);
    }

    private static Boolean isReorderCase(Case cas) {
        return cas.Service_Type__c == 'HFMS'
            && cas.Reorder_Status__c == 'Valid ReOrder Accepted'
            && cas.BrightreePTKey__c != null;
    }

    private static void sendReorderToBilling(Set<Id> caseIds) {
        try {
            List<Case> cases = BrightreeBillingHelper.getCaseList(caseIds);
            BrightreeBillingHelper BTHelperInit = new BrightreeBillingHelper();
            BTHelperInit.BuildSendToBilling(cases, new Map<Id, Case>());
            for(Case cas : cases) {
                caseWrapperClass objWrapper = BTHelperInit.mapCaseIdCaseWrapper.get(cas.Id);
                objWrapper.orderType = '3';
                if (objWrapper.payorsField != null) {
                    for (caseWrapperClass.Payor objpayorsField : objWrapper.payorsField) {
                        objpayorsField.MOStartDate = String.valueOf(cas.MO_Start_Date__c);
                        objpayorsField.LengthofNeed = String.valueOf(cas.Estimated_Length_Of_Need__c);
                        objpayorsField.LengthofNeedUnits = cas.Estimated_Length_Of_Need_Units__c;
                        objpayorsField.PrescribingPhysician = cas.Prescribing_Physician__r?.Name;
                    }
                }
            }
            BTHelperInit.globalEventClass = CLASS_NAME;
            BTHelperInit.PublishSendToBilling();
        } catch (Exception e) {
            ErrorLogger.logError('Exception','Trigger', CLASS_NAME , 'PublishSendToBiling_error', '',null, e, null);
        }
    }
}
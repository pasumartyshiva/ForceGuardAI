public without sharing class ProblemCodeTriggerHandler {
    public static void onAfterInsert(List<Problem_Code__c> newList) {
        setCaseComplaintStatus(newList);
    }

    public static void onAfterUpdate(List<Problem_Code__c> newList, Map<Id, Problem_Code__c> oldMap) {
        List<Problem_Code__c> toProcess = new List<Problem_Code__c>();
        Set<String> cdxCodes = ProblemCodeService.PROBLEM_CODES.get('CDx_CCR');
        Set<String> lvCodes = ProblemCodeService.PROBLEM_CODES.get('LifeVest_CCR');
        for (Problem_Code__c pCode : newList) {
            Problem_Code__c old = oldMap.get(pCode.Id);
            if (pCode.Problem_Code__c != old.Problem_Code__c) {
                String code = ProblemCodeService.getCode(pCode);
                String oldCode = ProblemCodeService.getCode(old);
                if (
                    cdxCodes.contains(code) && !cdxCodes.contains(oldCode) ||
                    !cdxCodes.contains(code) && cdxCodes.contains(oldCode) ||
                    lvCodes.contains(code) && !lvCodes.contains(oldCode) ||
                    !lvCodes.contains(code) && lvCodes.contains(oldCode)
                ) {
                    toProcess.add(pCode);
                }
            }
        }
        if (!toProcess.isEmpty()) setCaseComplaintStatus(toProcess);
    }

    public static void onAfterDelete(List<Problem_Code__c> newList) {
        setCaseComplaintStatus(newList);
    }

    public static void onAfterUndelete(List<Problem_Code__c> newList) {
        setCaseComplaintStatus(newList);
    }

    private static void setCaseComplaintStatus(List<Problem_Code__c> problemCodes) {
        List<Id> caseIds = new List<Id>();
        for (Problem_Code__c pCode : problemCodes) {
            if (pCode.Case__c != null) caseIds.add(pCode.Case__c);
        }
        List<Case> cases = [SELECT Id, RecordTypeId FROM Case WHERE Id IN :caseIds];
        Map<Id, String> complaintStatusMap = ProblemCodeService.getComplaintStatus(cases);
        for (Case cas : cases) {
            cas.Is_this_a_complaint__c = complaintStatusMap.get(cas.Id);
        }
        update cases;
    }
}
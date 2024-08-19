/**
 * Apex Class: ProblemCodeService
 * Author: Carl Judge
 * Date: 05.23.2024
 * Description: Provides services related to problem codes.
 */

public without sharing class ProblemCodeService {
    public static final String VALIDATION_ERROR = 'Problem Codes indicate Complaint. Please review.';
    public static final Map<String, Set<String>> PROBLEM_CODES; // mapped by case record type
    static {
        PROBLEM_CODES = new Map<String, Set<String>>();
        for (ComplaintProblemCode__mdt pCode : ComplaintProblemCode__mdt.getAll().values()) {
            if (!PROBLEM_CODES.containsKey(pCode.RecordType__c)) {
                PROBLEM_CODES.put(pCode.RecordType__c, new Set<String>());
            }
            PROBLEM_CODES.get(pCode.RecordType__c).add(pCode.ProblemCode__c);
        }
    }

    // Returns the correct complaint status for a list of cases
    public static Map<Id, String> getComplaintStatus(List<Case> cases) {
        Map<Id, List<Problem_Code__c>> pCodesByCase = new Map<Id, List<Problem_Code__c>>();
        for (Problem_Code__c pCode : [SELECT Case__c, Problem_Code__c FROM Problem_Code__c WHERE Case__c IN :cases]) {
            if (!pCodesByCase.containsKey(pCode.Case__c)) {
                pCodesByCase.put(pCode.Case__c, new List<Problem_Code__c>());
            }
            pCodesByCase.get(pCode.Case__c).add(pCode);
        }

        Map<Id, String> resultsMap = new Map<Id, String>();
        RecordTypeHelper recTypeHelper = new RecordTypeHelper();
        for (Case cas : cases) {
            resultsMap.put(cas.Id, isComplaint(pCodesByCase.get(cas.Id), recTypeHelper.getRecTypeDevName(cas)));
        }
        return resultsMap;
    }

    // Sets the complaint status when the record type of a case changes
    public static void setComplaintStatusOnCaseRecordTypeChange(List<Case> newList, Map<Id, Case> oldMap) {
        RecordTypeHelper ccrChecker = new RecordTypeHelper();
        List<Case> casesToProcess = new List<Case>();
        for (Case cas : newList) {
            Case old = oldMap.get(cas.Id);
            if (cas.RecordTypeId != old.RecordTypeId && (ccrChecker.isCcr(cas) || ccrChecker.isCcr(old))) {
                casesToProcess.add(cas);
            }
        }
        if (!casesToProcess.isEmpty()) {
            Map<Id, String> complaintStatusMap = getComplaintStatus(casesToProcess);
            for (Case cas : casesToProcess) {
                cas.Is_this_a_complaint__c = complaintStatusMap.get(cas.Id);
            }
        }
    }

    // For CCR Cases, validates the change of Is_this_a_complaint__c from Yes
    public static void validateComplaintStatusChange(List<Case> newList, Map<Id, Case> oldMap) {
        RecordTypeHelper ccrChecker = new RecordTypeHelper();
        List<Case> toValidate = new List<Case>();
        for (Case cas : newList) {
            if (cas.Is_this_a_complaint__c != 'Yes' && oldMap.get(cas.Id).Is_this_a_complaint__c == 'Yes' && ccrChecker.isCcr(cas)) {
                toValidate.add(cas);
            }
        }
        if (!toValidate.isEmpty()) {
            Map<Id, String> complaintStatusMap = getComplaintStatus(toValidate);
            for (Case cas : toValidate) {
                if (complaintStatusMap.get(cas.Id) == 'Yes') {
                    cas.addError(VALIDATION_ERROR);
                }
            }
        }
    }

    // Extracts and formats the problem code from the Problem_Code__c object
    public static String getCode(Problem_Code__c problemCode) {
        return problemCode?.Problem_Code__c?.substringBefore(' ')?.toUpperCase();
    }

    private static String isComplaint(List<Problem_Code__c> pCodes, String recType) {
        if (pCodes != null && !pCodes.isEmpty()) {
            for (Problem_Code__c pCode : pCodes) {
                if (isProblemCode(pCode, recType)) {
                    return 'Yes';
                }
            }
        }
        return 'No';
    }

    private static Boolean isProblemCode(Problem_Code__c pCode, String recType) {
        return PROBLEM_CODES.containsKey(recType)
            && PROBLEM_CODES.get(recType).contains(getCode(pCode));
    }

    private class RecordTypeHelper {
        private final Map<Id, RecordTypeInfo> recTypeMap = SObjectType.Case.getRecordTypeInfosById();

        public String getRecTypeDevName(Case cas) {
            return recTypeMap.get(cas.RecordTypeId).developerName;
        }

        public Boolean isCcr(Case cas) {
            return PROBLEM_CODES.containsKey(getRecTypeDevName(cas));
        }
    }
}
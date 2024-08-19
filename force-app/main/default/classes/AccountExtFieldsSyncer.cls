public with sharing class AccountExtFieldsSyncer {
    // add any fields that need to be synced to this set. If there is no additional logic, no other
    // changes are needed
    private static final Set<String> SYNC_FIELDS = new Set<String>{
        'BrightreePTKeyLV__c',
        'BrightreePTKey__c',
        'CloudpatID__c',
        'Facility_Id__c',
        'HNumber__c',
        'Hospital_Id__c',
        'MNumber__c',
        'MasterPatientNum__c',
        'Network_Id__c',
        'Network_Parent_Id__c',
        'PatmanFacilityID__c',
        'PatmanPatientID__c',
        'Payor_Key__c',
        'SNumber__c',
        'TeachingId__c',
        'WorkstationPatientID__c',
        'ZCDEpicorCustomerNumber__c',
        'ZNumber__c',
        'ZPMFacilityID__c',
        'ZSEpicorCustomerNumber__c'
    };

    private static final Set<Id> ORDER_REC_TYPE_IDS = new Set<Id>{
        CT_RecordTypeHelper.getRTByDevName('Case', 'Order'),
        CT_RecordTypeHelper.getRTByDevName('Case', 'ReOrder')
    };

    public static void onAfterAccountUpdate(List<Account> newList, Map<Id, Account> oldMap) {
        List<Account> toSync = new List<Account>();
        for (Account acc : newList) {
            for (String fldName : SYNC_FIELDS) {
                if (acc.get(fldName) != oldMap.get(acc.Id).get(fldName)) {
                    toSync.add(acc);
                    break;
                }
            }
        }
        if (!toSync.isEmpty()) syncFromAccount(toSync);
    }

    public static void onBeforeCaseInsertUpdate(List<Case> cases, Map<Id, Case> oldMap) {
        List<Case> toSync = new List<Case>();
        for (Case cas : cases) {
            Case old = oldMap?.get(cas.Id);
            if (ORDER_REC_TYPE_IDS.contains(cas.RecordTypeId) && (old == null || caseChanged(cas, old))) {
                toSync.add(cas);
            }
        }
        if (!toSync.isEmpty()) syncToCases(toSync);
    }

    private static Boolean caseChanged (Case cas, Case old) {
        return !ORDER_REC_TYPE_IDS.contains(old.RecordTypeId)
            || cas.Service_Type__c != old.Service_Type__c
            || cas.AccountId != old.AccountId;
    }

    private static void syncFromAccount(List<Account> accounts) {
        List<Case> cases = getCases(accounts);
        if (!cases.isEmpty()) {
            Map<Id, Account> accountMap = new Map<Id, Account>(accounts);
            for (Case cas : cases) {
                mapAccountToCase(accountMap.get(cas.AccountId), cas);
            }
            update cases;
        }
    }

    private static void syncToCases(List<Case> cases) {
        List<Id> accIds = new List<Id>();
        for (Case cas : cases) {
            accIds.add(cas.AccountId);
        }
        Map<Id, Account> accMap = new Map<Id, Account>((List<Account>)Database.query(
            'SELECT Id, ' + String.join(SYNC_FIELDS, ',') + ' FROM Account WHERE Id IN :accIds'
        ));
        for (Case cas : cases) {
            mapAccountToCase(accMap.get(cas.AccountId), cas);
        }
    }

    private static List<Case> getCases(List<Account> accounts) {
        return [
            SELECT Id, AccountId, Service_Type__c
            FROM Case
            WHERE RecordTypeId IN :ORDER_REC_TYPE_IDS
            AND AccountId IN :accounts
        ];
    }

    private static Case mapAccountToCase(Account acc, Case cas) {
        for (String fldName : SYNC_FIELDS) {
            cas.put(fldName, acc?.get(fldName));
        }
        // fields with specific logic here
        cas.BrightreePTKey__c           = !isLifeVest(cas) ? acc?.BrightreePTKey__c : null;
        cas.BrightreePTKeyLV__c         = isLifeVest(cas) ? acc?.BrightreePTKeyLV__c : null;
        cas.ZCDEpicorCustomerNumber__c  = !isLifeVest(cas) ? acc?.ZCDEpicorCustomerNumber__c : null;
        cas.ZSEpicorCustomerNumber__c   = isLifeVest(cas) ? acc?.ZSEpicorCustomerNumber__c : null;
        cas.ZNumber__c                  = isLifeVest(cas) ? acc?.ZNumber__c : null;
        cas.HNumber__c                  = cas.Service_Type__c == 'HST' ? acc?.HNumber__c : null;
        cas.MNumber__c                  = cas.Service_Type__c == 'MST' || cas.Service_Type__c == 'CEM' ? acc?.MNumber__c : null;
        cas.SNumber__c                  = cas.Service_Type__c == 'HFMS' ? acc?.SNumber__c : null;
        return cas;
    }

    private static Boolean isLifeVest(Case cas) {
        return cas.Service_Type__c == 'LifeVest';
    }
}
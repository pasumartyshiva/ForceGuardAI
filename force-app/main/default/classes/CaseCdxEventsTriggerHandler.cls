/**
 * Apex Class: CaseCdxEventsTriggerHandler
 * Author: Carl Judge
 * Date: 05.29.2024
 * Description: Handles sending cdx events from a case update
 */

public without sharing class CaseCdxEventsTriggerHandler {
    @TestVisible private static final String CDX_EVENT_TYPE = 'Able to Dispense CDx';
    @TestVisible private static final String HST_EVENT_TYPE = 'Dispensing Decision HST';
    @TestVisible private static final String CDX_WORKSTATION_EVENT_TYPE = 'CDx Workstation Status Updated';
    @TestVisible private static final String USER_NUM = '8666';
    @TestVisible private static final String CUSTOM_STATUS_COMMENT = '\n\n Able to Dispense HSAT 95800;\n\n';
    private static final Map<String, Map<String, String>> HST_CUSTOM_STATUS_MAP; // Dispensing Decision => Reason for Denial => Custom Status
    static {
        HST_CUSTOM_STATUS_MAP = getHstCustomStatusMap();
    }

    public static void onAfterUpdate(List<Case> newList, Map<Id, Case> oldMap) {
        List<Case> cdxCases = new List<Case>();
        List<Case> cdxWorkstationCases = new List<Case>();
        List<Case> hstCases = new List<Case>();
        for (Case cas : newList) {
            Case old = oldMap.get(cas.Id);
            if (isATD(cas, old)) {
                if (cas.Service_Type__c != 'LifeVest') cdxCases.add(cas);
                if (cas.Service_Type__c == 'HST') hstCases.add(cas);
            } else if (workstationStatusChanged(cas, old)) {
                if (cas.Service_Type__c != 'LifeVest') cdxWorkstationCases.add(cas);
            }
        }
        if (!cdxCases.isEmpty()) handleCdxCases(cdxCases);
        if (!cdxWorkstationCases.isEmpty()) handleCdxWorkstationCases(cdxWorkstationCases);
        if (!hstCases.isEmpty()) handleHstCases(hstCases);
    }

    private static Boolean workstationStatusChanged(Case cas, Case old) {
        return cas.Workstation_Status__c != old.Workstation_Status__c && cas.Workstation_Status__c != null;
    }

    private static Boolean isATD(Case cas, Case old) {
        return cas.Dispensing_Decision__c != old.Dispensing_Decision__c && cas.Dispensing_Decision__c != null;
    }

    private static void handleCdxCases(List<Case> cases) {
        Map<Id, CodeSet> cSetMap = getCodeSetsByCaseId(cases);
        List<CdxPayload> payloads = new List<CdxPayload>();
        for (Case cas : cases) {
            payloads.add(new CdxPayload(cas, cSetMap.get(cas.Id)));
        }
        publishPayloads(payloads);
    }

    private static void handleCdxWorkstationCases(List<Case> cases) {
        Map<Id, CodeSet> cSetMap = getCodeSetsByCaseId(cases);
        List<CdxWorkstationPayload> payloads = new List<CdxWorkstationPayload>();
        for (Case cas : cases) {
            payloads.add(new CdxWorkstationPayload(cas, cSetMap.get(cas.Id)));
        }
        publishPayloads(payloads);
    }

    private static void handleHstCases(List<Case> cases) {
        Map<Id, Account> accMap = getAccountsById(cases);
        List<HstPayload> payloads = new List<HstPayload>();
        for (Case cas : cases) {
            payloads.add(new HstPayload(cas, accMap.get(cas.AccountId)));
        }
        publishPayloads(payloads);
    }

    private static Map<Id, CodeSet> getCodeSetsByCaseId(List<Case> cases) {
        Map<Id, CodeSet> cSetMap = new Map<Id, CodeSet>();
        for (PatientMedicalProcedure procedure : [
            SELECT Order__c, Code_Set__r.MonitorServiceTypeId__c
            FROM PatientMedicalProcedure
            WHERE Order__c IN :cases
            ORDER BY CreatedDate
        ]) {
            cSetMap.put(procedure.Order__c, procedure.Code_Set__r);
        }
        return cSetMap;
    }

    private static Map<Id, Account> getAccountsById(List<Case> cases) {
        List<Id> accIds = new List<Id>();
        for (Case cas : cases) {
            accIds.add(cas.AccountId);
        }
        return new Map<Id, Account>([SELECT Id, LastName, PersonBirthdate FROM Account WHERE Id IN :accIds]);
    }

    private static void publishPayloads(List<Payload> payloads) {
        try {
            List<SalesforceUpdates__e> events = new List<SalesforceUpdates__e>();
            for (Payload pLoad : payloads) {
                SalesforceUpdates__e event = new SalesforceUpdates__e();
                event.Object_Type__c = 'Case';
                event.Event_Type__c = pLoad.getEventType();
                event.RecordId__c = pLoad.getRecId();
                event.ChangedFields__c = pLoad.toJson();
                events.add(event);
            }
            if (!events.isEmpty()) {
                List<Database.SaveResult> results = EventBus.publish(events);
                ErrorLogger.logError('Events', 'Trigger', 'CaseAbleToDispenseTriggerHandler', 'publishPayloads', 'Events result: ' + JSON.serialize(results), JSON.serialize(events), null, null);
            }
        } catch (Exception e) {
            ErrorLogger.logError('Exception', 'Trigger', 'CaseAbleToDispenseTriggerHandler', 'publishPayloads', 'Events Failed to Send', null, e, null);
        }
    }

    private static Map<String, Map<String, String>> getHstCustomStatusMap() {
        Map<String, Map<String, String>> statusMap = new Map<String, Map<String, String>>();
        for (HSTCustomStatusMapping__mdt mapping : HSTCustomStatusMapping__mdt.getAll().values()) {
            if (!statusMap.containsKey(mapping.DispensingDecision__c)) {
                statusMap.put(mapping.DispensingDecision__c, new Map<String, String>());
            }
            statusMap.get(mapping.DispensingDecision__c).put(mapping.SpecificReasonforDenial__c, mapping.CustomStatus__c);
        }
        return statusMap;
    }

    private abstract class Payload {
        private transient final Case cas;
        private transient final String eventType;

        public Payload(Case cas, String eventType) {
            this.cas = cas;
            this.eventType = eventType;
        }

        public String getRecId() {
            return cas.Id;
        }

        public String getEventType() {
            return eventType;
        }

        public virtual String toJson() {
            return JSON.serialize(this);
        }
    }

    private class CdxPayload extends Payload {
        private final String OrderId;
        private final String UserNum;
        private final String MonitorServiceTypeId;
        private final String DispensingDecision;

        public CdxPayload(Case cas, CodeSet cSet) {
            super(cas, CDX_EVENT_TYPE);
            OrderId = cas.WorkstationOrderID__c;
            UserNum = USER_NUM;
            MonitorServiceTypeId = cSet?.MonitorServiceTypeId__c;
            DispensingDecision = cas.Dispensing_Decision__c;
        }
    }

    private class CdxWorkstationPayload extends Payload {
        private final String OrderId;
        private final String UserNum;
        private final String MonitorServiceTypeId;
        private final String DispensingDecision;
        private final String EOrderStatusTypesCM;

        public CdxWorkstationPayload(Case cas, CodeSet cSet) {
            super(cas, CDX_WORKSTATION_EVENT_TYPE);
            OrderId = cas.WorkstationOrderID__c;
            UserNum = USER_NUM;
            MonitorServiceTypeId = cSet?.MonitorServiceTypeId__c;
            DispensingDecision = cas.Dispensing_Decision__c;
            EOrderStatusTypesCM = String.valueOf(CaseMappings.workstationStatusLabelsToMappings.get(cas.Workstation_Status__c)?.CDx_Value__c);
        }
    }

    private class HstPayload extends Payload {
        private final Account acc;

        public HstPayload(Case cas, Account acc) {
            super(cas, HST_EVENT_TYPE);
            this.acc = acc;
        }

        public override String toJson() {
            Map<String, Object> jsonMap = new Map<String, Object>();
            jsonMap.put('lastName', acc?.LastName);
            jsonMap.put('dateOfBirth', String.valueOf(acc?.PersonBirthdate));
            jsonMap.put('workstationId', cas.WorkstationPatientID__c);
            jsonMap.put('CP|CustomStatus', getCustomStatus());
            jsonMap.put('CP|CustomStatusComment', CUSTOM_STATUS_COMMENT);
            return JSON.serialize(jsonMap);
        }

        private String getCustomStatus() {
            if (!String.isEmpty(cas.SpecificReasonforDenial__c) && HST_CUSTOM_STATUS_MAP.containsKey(cas.Dispensing_Decision__c)) {
                for (String denialReason : cas.SpecificReasonforDenial__c.split(';')) {
                    if (HST_CUSTOM_STATUS_MAP.get(cas.Dispensing_Decision__c).containsKey(denialReason)) {
                        return HST_CUSTOM_STATUS_MAP.get(cas.Dispensing_Decision__c).get(denialReason);
                    }
                }
            }
            return HST_CUSTOM_STATUS_MAP.get(cas.Dispensing_Decision__c)?.get('Default');
        }
    }
}
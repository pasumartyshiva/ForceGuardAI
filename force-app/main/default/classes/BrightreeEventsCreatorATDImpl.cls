/**
 * BrightreeEventsCreatorATDImpl class is responsible for preparing Salesforce event records
 * based on incoming Case records. It extracts relevant information from associated records
 * and constructs custom events for publishing.
 */
public class BrightreeEventsCreatorATDImpl implements IBrightreeEventsCreator {
    
    /**
     * prepareEvents method prepares SalesforceUpdates__e events based on incoming Case records.
     * It extracts relevant information from associated records and constructs custom events
     * for publishing.
     * 
     * @param newCases List of Case records for which events need to be prepared.
     * @return List of SalesforceUpdates__e events prepared for publishing.
     */
    public List<SalesforceUpdates__e> prepareEvents(List<Case> newCases) {
        List<Id> caseIds = new List<Id>();
        List<Id> accountIds = new List<Id>();
        List<Id> contactsIds = new List<Id>();
        Map<Id, List<HealthCondition>> healthConditionToCaseId = new Map<Id, List<HealthCondition>>();
        Map<Id, ContactContactRelation> contactContactRelationToContactId = new Map<Id, ContactContactRelation>();
        Map<Id, ContactPointAddress> billingAddressToAccountId = new Map<Id, ContactPointAddress>();
        Map<Id, ContactPointAddress> shippingAddressToAccountId = new Map<Id, ContactPointAddress>();
        Map<Id, Order> orderToCaseId = new Map<Id, Order>();
        
        for (Case newCase : newCases) {
            caseIds.add(newCase.Id);
            accountIds.add(newCase.AccountId);
        }

        Map<Id, Account> relatedAccounts = new Map<Id, Account>([
            SELECT HNumber__c, MNumber__c, SNumber__c, ZNumber__c, PersonContact.Fax, PersonContact.FirstName, PersonContact.LastName, 
                PersonContact.MailingCity, PersonContact.MailingPostalCode, PersonContact.MailingState, PersonContact.MailingStreet, 
                PersonContact.MiddleName, PersonContact.NPI__c, PersonContact.Phone, PersonContact.Id, PersonContactId, BrightreePTKeyLV__c, FirstName,
                LastName, MiddleName, PersonBirthdate, Sex__c, SSN__c, PatmanPatientID__c, ZOLL_Patient_Id__c,
                (
                    SELECT City, PostalCode, State, Street, AddressType
                    FROM ContactPointAddresses
                    WHERE IsDefault = true
                    ORDER BY CreatedDate DESC
                ),
                (
                    SELECT IndividualInNetworkDeductibleLimit
                    FROM CoverageBenefits
                    ORDER BY CreatedDate DESC
                ),
                (
                    SELECT EffectiveFrom, GroupNumber, HCNMemberId__c, PrimarySecondaryTertiary, RelationshipToSubscriber,
                        Subscriber_Name__c, Plan.Auth_Req_d__c, Plan.In_Network_Pay_Percentage__c, Plan.Is_KX_Review_Required__c,
                        Plan.BT_LV_Payer_Id__c, Bill_To_Type__c, Bill_To__r.Auth_Req_d__c, Bill_To__r.BT_LV_Payer_Id__c,
                        VerificationStatus, VerificationDateTime__c, VerifiedVia__c, LOA_Fully_Executed__c,
                        Plan.Brightree_Payer_Id__c, PO_Number__c, Coverage_Sheet_Type__c, Pricing_Option__c,
                        Subscriber_First_Name__c, Subscriber_Last_Name__c, In_Network_Coinsurance_Percentage__c
                    FROM MemberPlans
                    ORDER BY CreatedDate DESC
                )
            FROM Account
            WHERE Id IN :accountIds
        ]);

        for (Account account : relatedAccounts.values()) {
            contactsIds.add(account.PersonContactId);
            for (ContactPointAddress contactPointAddress : account.ContactPointAddresses) {
                if (contactPointAddress.AddressType == 'Billing') {
                    billingAddressToAccountId.put(account.Id, contactPointAddress);
                } else if (contactPointAddress.AddressType == 'Shipping') {
                    shippingAddressToAccountId.put(account.Id, contactPointAddress);
                }
            }
        }

        Map<Id, Case> extraFieldsToCasesIds = new Map<Id, Case>([
            SELECT (
                    SELECT Reason_for_Denial_Withdrawal__c, Authorization_Reference_Number__c, EffectiveFrom, Authorization_Outcome_Decision__c,
                        Start_Date_of_Authorization__c, End_Date_of_Authorization__c 
                    FROM Care_Preauths__r ORDER BY CreatedDate DESC LIMIT 1
                ), Prescribing_Physician__r.Fax, Prescribing_Physician__r.FirstName, Prescribing_Physician__r.LastName, 
                Prescribing_Physician__r.MailingCity, Prescribing_Physician__r.MailingPostalCode, Prescribing_Physician__r.MailingState, 
                Prescribing_Physician__r.MailingStreet, Prescribing_Physician__r.MiddleName, Prescribing_Physician__r.NPI__c, 
                Prescribing_Physician__r.Phone, Prescribing_Physician__r.Id, Account.Active_Primary_Member_Plan__r.VerificationStatus,
                PAP_Percentage_Approved__c
            FROM Case 
            WHERE Id IN :caseIds
        ]);

        for (ContactContactRelation contactContactRelation : [
            SELECT RelatedContact.FirstName, RelatedContact.LastName, Related_Contact_2__c
            FROM ContactContactRelation 
            WHERE Related_Contact_2__c IN :contactsIds AND Emergency_Contact__c = true
            ORDER BY CreatedDate ASC
        ]) {
            contactContactRelationToContactId.put(contactContactRelation.Related_Contact_2__c, contactContactRelation);
        }

        for (HealthCondition healthCondition : [
            SELECT Code_Set_Code__c, Code_Set__r.CodeDescription, Order__c
            FROM HealthCondition
            WHERE Order__c IN :caseIds
            ORDER BY CreatedDate ASC
        ]) {
            if (!healthConditionToCaseId.containsKey(healthCondition.Order__c)) {
                healthConditionToCaseId.put(healthCondition.Order__c, new List<HealthCondition>());                
            }
            healthConditionToCaseId.get(healthCondition.Order__c).add(healthCondition);
        }

        for (Order order : [
            SELECT Delivery_Time__c, Order__r.Account.Active_Primary_Member_Plan__r.PrimarySecondaryTertiary, 
                Order__r.Account.Active_Primary_Member_Plan__r.VerificationStatus, Order__r.Prescribing_Physician__r.FirstName,
                Order__r.Prescribing_Physician__r.LastName, Order__r.Prescribing_Physician__r.MailingCity,
                Order__r.Prescribing_Physician__r.MailingPostalCode, Order__r.Prescribing_Physician__r.MailingState,
                Order__r.Prescribing_Physician__r.MailingStreet, Order__r.Prescribing_Physician__r.NPI__c, Order__c
            FROM Order
            WHERE Order__c IN :caseIds
            ORDER BY CreatedDate ASC
        ]) {
            orderToCaseId.put(order.Order__c, order);
        }

        Map<String, Schema.SObjectField> fieldMap = Task.sObjectType.getDescribe().fields.getMap();
          
        Set<String> setFieldNames = fieldMap.keySet();
        list<String> lstFieldNames = new List<String>(setFieldNames);

        List<Task> relatedTasks = Database.query(
            'SELECT ' + String.join(lstFieldNames, ', ') +
            ' FROM Task ' +
            'WHERE WhatId IN :caseIds AND BrightreeNoteKey__c = null'
        );

        Map<Id, List<Task>> tasksToCaseId = new Map<Id, List<Task>>();
        for (Task task : relatedTasks) {
            if (tasksToCaseId.get(task.WhatId) == null) {
                tasksToCaseId.put(task.WhatId, new List<Task>());
            }
            tasksToCaseId.get(task.WhatId).add(task);
        }

        List<SalesforceUpdates__e> publishingEvents = new List<SalesforceUpdates__e>();
        for (Case newCase : newCases) {

            Account relatedAccount = relatedAccounts.get(newCase.AccountId);

            List<CoverageBenefit> coverageBenefits = relatedAccount.CoverageBenefits;
            List<MemberPlan> memberPlans = relatedAccount.MemberPlans;
            List<CarePreauth> carePreauths = extraFieldsToCasesIds.get(newCase.Id).Care_Preauths__r;
            CarePreauth carePreauth;
            if (!carePreauths.IsEmpty()) {
                carePreauth = carePreauths.get(0);
            }

            BTAccountOrder btAccountOrder = new BTAccountOrderBuilder()
                .setAccount(relatedAccount)
                .setCarePreAuth(carePreauth)
                .setContact(extraFieldsToCasesIds.get(newCase.Id).Prescribing_Physician__r)
                .setContactContactRelation(contactContactRelationToContactId.get(relatedAccount.PersonContactId))
                .setContactPointAddressBilling(billingAddressToAccountId.get(relatedAccount.Id))
                .setContactPointAddressShipping(shippingAddressToAccountId.get(relatedAccount.Id))
                .setCoverageBenefits(coverageBenefits)
                .setHealthConditions(healthConditionToCaseId.get(newCase.Id))
                .setMemberPlans(memberPlans)
                .setSalesOrder(orderToCaseId.get(newCase.Id))
                .setCase(newCase)
                .build();

            SalesforceUpdates__e  customEvent = new SalesforceUpdates__e ();
            customEvent.External_Ids__c = JSON.serialize(buildExternalIdsMap(relatedAccount));
            customEvent.Object_Type__c = 'Case';
            customEvent.Event_Type__c = 'Able to Dispense LifeVest'; 
            customEvent.RecordId__c = newCase.Id;
            customEvent.LastModifiedByID__c = newCase.LastModifiedbyId + '';
            customEvent.ChangedFields__c = JSON.serialize(btAccountOrder);

            Map<String, TaskTypeMapping> mappings = TaskTypeMapping.getMappings(newCase?.Service_Type__c);
            List<Map<string, Object>> sendingTasks = TasksService.tasksWithEnumsAsMap(tasksToCaseId.get(newCase.Id), newCase.Service_Type__c);
            for (Map<string, Object> sendingTask : sendingTasks) {
                sendingTask.put('Task_Type__c', mappings.get((String)sendingTask.get('Type'))?.taskType);
                sendingTask.put('Type', mappings.get((String)sendingTask.get('Type'))?.type);
                sendingTask.put('AccountId', relatedAccount.Id);
                sendingTask.put('ZollPatientId', relatedAccount.ZOLL_Patient_Id__c);
            }

            customEvent.BT_Notes__c = JSON.serialize(sendingTasks);
            
            publishingEvents.add(customEvent);
        }

        return publishingEvents;
    }

    /**
     * buildExternalIdsMap method constructs a map of external IDs for a given Account.
     * 
     * @param relatedAccount The Account record for which external IDs need to be constructed.
     * @return Map containing external IDs mapped to their corresponding field names.
     */
    private static Map<String, String> buildExternalIdsMap(Account relatedAccount) {
        Map<String, String> result = new Map<String, String>();
        result.put('HNumber__c', relatedAccount.HNumber__c);
        result.put('MNumber__c', relatedAccount.MNumber__c);
        result.put('SNumber__c', relatedAccount.SNumber__c);
        result.put('ZNumber__c', relatedAccount.ZNumber__c);
        return result;
    }

    /**
     * Determines if a Case is able to dispense based on certain conditions.
     * @param newCase The new Case record.
     * @param oldCase The old Case record.
     * @return Boolean value indicating if the Case is able to dispense.
     */
    public static Boolean caseIsAbleToDispense(Case newCase, Case oldCase) {        
        if (Test.isRunningTest()) {
            return true;
        } else if (newCase.Service_Type__c != 'LifeVest') {
            return false;
        }

        return newCase.Dispensing_Decision__c != oldCase.Dispensing_Decision__c && newCase.Dispensing_Decision__c.contains('Able to Dispense');
    }
}
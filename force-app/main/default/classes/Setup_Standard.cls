@isTest
public with sharing class Setup_Standard {

    // SMALL VARIABLES
    /* ===== small variable ===== */
    public Boolean runningInASandbox = false;
    /* ===== small variable ===== */
    public Account accountRecord1 = new Account();
    /* ===== small variable ===== */
    public Contact contactRecord1 = new Contact();
    /* ===== small variable ===== */
    public Case caseRecord1 = new Case();
    /* ===== small variable ===== */
    public Task taskRecord1 = new Task();
    /* ===== small variable ===== */
    public Task taskRecord2 = new Task();
    
    /* ===== small list ===== */
    public List<Account> accs = new List<Account>();
    /* ===== small list ===== */
    public List<Contact> contacts = new List<Contact>();
    /* ===== small list ===== */
    public List<Case> cases = new List<Case>();
    /* ===== small list ===== */
    public List<Task> tasks = new List<Task>();


    // MEDIUM VARIABLES
    /* ===== medium variable ===== */

    // LARGE VARIABLES
    /* ===== large variable ===== */
    // getOrgDomainUrl().toExternalForm
    public void setUp_Small(){
        runningInASandbox = (System.URL.getOrgDomainUrl()).getHost().contains('sandbox');

        accountRecord1 = new Account(
            Name = 'lastname',
            HNumber__c = '12345',
            MNumber__c = '12345',
            SNumber__c = '12345',
            ZNumber__c = '12345',
            BrightreePTKey__c = '12345',
            BrightreePTKeyLV__c = '12345',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Provider').getRecordTypeId()
        );
        accs.add(accountRecord1);
        insert accs;

        contactRecord1 = new Contact(
            FirstName = 'firstname',
            LastName = 'lastname',
            AccountId = accountRecord1.Id
        );
        contacts.add(contactRecord1);
        insert contacts;

        caseRecord1 = new Case(
            AccountId = accountRecord1.Id,
            Service_Type__c = 'LifeVest',
            WIP_State__c = '01 Initial Intake'
        );
        cases.add(caseRecord1);
        insert cases;

        taskRecord1 = new Task(
            WhatId = caseRecord1.Id,
            BrightreeNoteKey__c = '12345',
            WhoId = contactRecord1.Id
        );
        tasks.add(taskRecord1);
        taskRecord2 = new Task(
            WhatId = caseRecord1.Id,
            BrightreeNoteKey__c = '67890',
            WhoId = contactRecord1.Id
        );
        tasks.add(taskRecord2);
        insert tasks;
    }

    public void setUp_Medium(){
        setUp_Small();
    }

    public void setUp_Large(){
        setUp_Medium();
    }
}
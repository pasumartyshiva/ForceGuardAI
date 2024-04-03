public with sharing class CT_DeleteEmptyGroupMembersBatch implements Database.Batchable<SObject> {

    private static final Integer BATCH_SCOPE_SIZE = 200;

    private static final String DEFAULT_QUERY = '' +
            ' SELECT Id' +
            ' FROM CT_GroupMember__c' +
            ' WHERE CT_Account__c = NULL' +
            ' AND CT_Contact__c = NULL' +
            ' AND CT_Opportunity__c = NULL';

    public Database.QueryLocator start(Database.BatchableContext ctx) {
        return Database.getQueryLocator(DEFAULT_QUERY);
    }

    public void execute(Database.BatchableContext ctx, List<SObject> scope) {
        Database.DeleteResult[] result = Database.delete(scope, false);
        for (Database.DeleteResult res : result) {
            if (!res.isSuccess()) {
                System.debug('Error on delete CT_GroupMember__c: jobId=' + ctx.getJobId() + '; errors: ' + res.getErrors());
            }
        }
    }

    public void finish(Database.BatchableContext ctx) {
        System.debug('finished');
    }

    public static void schedule() {
        CT_BatchService.scheduleBatch(new CT_DeleteEmptyGroupMembersBatch(), BATCH_SCOPE_SIZE);
    }
}
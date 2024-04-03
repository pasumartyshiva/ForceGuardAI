public with sharing class HierarchySharingBatch implements Database.Batchable<SObject>, Database.Stateful {
    private static final Integer BATCH_SCOPE_SIZE = 200;
    private static final String CREATE_BATCH = 'create';
    private static final String DELETE_BATCH = 'delete';
    private String batchVariant;
    private String sObjectToShare;

    private static final String DEFAULT_QUERY = '' +
            ' SELECT Id, OwnerId' +
            ' FROM ';

    private HierarchySharingBatch(String batchVariant, String sObjectToShare) {
        this.batchVariant = batchVariant;
        this.sObjectToShare = sObjectToShare;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(DEFAULT_QUERY + sObjectToShare);
    }

    public void execute(Database.BatchableContext bc, List<SObject> sObjectToCalculateShare) {
        if (batchVariant == CREATE_BATCH) {
            HierarchySharingService.createSharing(sObjectToCalculateShare);
        } else if (batchVariant == DELETE_BATCH) {
            HierarchySharingService.deleteSharing(sObjectToCalculateShare);
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('finished');
    }

    public static Id runCreateSharingBatch(String sObjectToShare) {
        if (!HierarchySharingService.isSharingPossible(sObjectToShare)) return null;
        HierarchySharingBatch hierarchySharingBatch = new HierarchySharingBatch(CREATE_BATCH, sObjectToShare);
        return Database.executeBatch(hierarchySharingBatch, BATCH_SCOPE_SIZE);
    }

    public static Id runDeleteSharingBatch(String sObjectToShare) {
        HierarchySharingBatch hierarchySharingBatch = new HierarchySharingBatch(DELETE_BATCH, sObjectToShare);
        return Database.executeBatch(hierarchySharingBatch, BATCH_SCOPE_SIZE);
    }
}
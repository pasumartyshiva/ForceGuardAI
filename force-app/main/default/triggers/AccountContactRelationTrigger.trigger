trigger AccountContactRelationTrigger on AccountContactRelation (before delete) {

    if (Trigger.isBefore) {
        if (Trigger.isDelete) {
            AccountContactRelationHandler.onBeforeDelete(Trigger.old);
        }
    }
}
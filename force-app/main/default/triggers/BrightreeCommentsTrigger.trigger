trigger BrightreeCommentsTrigger on Brightree_Comments__c (after insert) {

    if (Trigger.isAfter && Trigger.isInsert) {
        BrightreeCommentsTriggerHandler.publishBTComments(Trigger.new);
    }

}
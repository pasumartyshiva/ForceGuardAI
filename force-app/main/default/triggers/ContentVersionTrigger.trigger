trigger ContentVersionTrigger on ContentVersion (after insert, after update) {

    // LUAN - This is required for sending every upload that is not to Mobile File Uploads to Brightree.
    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)) {
        SendContentVersionToBrightree.publishDocumentToBrightree(Trigger.new, Trigger.oldMap);
    }
    
    if (Trigger.isAfter && (Trigger.isUpdate || Trigger.isInsert)) {
        ContentVersionHelper.processFiles(Trigger.new);
    }
}
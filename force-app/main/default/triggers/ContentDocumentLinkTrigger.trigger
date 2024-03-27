trigger ContentDocumentLinkTrigger on ContentDocumentLink (after insert,after delete) {
    if(trigger.isInsert) {   
        ContentDocumentLinkHelper.updateAccounts(Trigger.new);
        ContentDocumentLinkHelper.updateCase(Trigger.new);
    }
    if(trigger.isDelete){
        ContentDocumentLinkHelper.updateAccounts(Trigger.old);  
    }
}
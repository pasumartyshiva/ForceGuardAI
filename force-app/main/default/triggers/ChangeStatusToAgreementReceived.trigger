trigger ChangeStatusToAgreementReceived on ServiceReport (After insert) {
    
    if(Trigger.isInsert && Trigger.isAfter)
    {
        updateWorkOrderToAgreementReceived abc= New updateWorkOrderToAgreementReceived();
        abc.updateWOStatus(Trigger.New);
                
    }


}
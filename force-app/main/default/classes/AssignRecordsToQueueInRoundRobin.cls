public class AssignRecordsToQueueInRoundRobin {

    @InvocableMethod(label='RoundRobin' description='Assign Records To Queue Members In RoundRobin')
    public static List<FlowOutput> assignRecords(List<FlowInput> input){
        
        List<String> listRecordIds = input.get(0).recordIds;
        List<String> listUserId = input.get(0).userIds;
        List<String> listObjectName = input.get(0)?.ObjectName;
        Set<String> setUserId = new Set<String>();
        setUserId.addAll(listUserId);
        listUserId.clear();
        listUserId.addAll(setUserId);
        List<ReturnOrder> listUpdatedRetOrder = new List<ReturnOrder>();
        List<Case> listUpdatedCase = new List<Case>();
        List< End_Of_Use_Request__c > listUpdatedEour = new List< End_Of_Use_Request__c >();

        Integer userIndex = 0;
        
        if(listObjectName[0] == 'Case'){
            for(Case casRec : [Select Id,ownerId from Case where Id IN:listRecordIds]){
                casRec.OwnerId = listUserId[userIndex];
                if(userIndex < listUserId.size()){
                    userIndex++;
                }
                if(userIndex == listUserId.size()){
                    userIndex = 0;
                }
                listUpdatedCase.add(casRec);
            }
            if(listUpdatedCase.size() > 0){
                update listUpdatedCase;
            }
        }else if(listObjectName[0] == 'ReturnOrder'){
            for(ReturnOrder retOrder : [Select Id,ownerId from ReturnOrder where Id IN:listRecordIds]){
                retOrder.OwnerId = listUserId[userIndex];
                if(userIndex < listUserId.size()){
                    userIndex++;
                }
                if(userIndex == listUserId.size()){
                    userIndex = 0;
                }
                listUpdatedRetOrder.add(retOrder);
            }
            if(listUpdatedRetOrder.size() > 0){
                update listUpdatedRetOrder;
            }
        }else{
            for(End_Of_Use_Request__c eour : [Select Id,ownerId from End_Of_Use_Request__c where Id IN:listRecordIds]){
                eour.OwnerId = listUserId[userIndex];
                if(userIndex < listUserId.size()){
                    userIndex++;
                }
                if(userIndex == listUserId.size()){
                    userIndex = 0;
                }
                listUpdatedEour.add(eour);
            }
            if(listUpdatedEour.size() > 0){
                update listUpdatedEour;
            }
        }
       
        return null;
    }
    
    public class FlowInput{
        
        @InvocableVariable
        public List<String> userIds;
        
        @InvocableVariable
        public List<String> recordIds;
        
        @InvocableVariable
        public List<String> ObjectName;
    }
    
    public class FlowOutput{
        
        @InvocableVariable
        public List<String> recordIds;
    }
}
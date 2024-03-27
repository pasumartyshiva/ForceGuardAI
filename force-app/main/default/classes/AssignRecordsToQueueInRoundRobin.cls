public class AssignRecordsToQueueInRoundRobin {

    @InvocableMethod(label='RoundRobin' description='Assign Records To Queue Members In RoundRobin')
    public static List<FlowOutput> assignRecords(List<FlowInput> input){
        
        List<String> listRecordIds = input.get(0).recordIds;
        List<String> listUserId = input.get(0).userIds;
        Set<String> setUserId = new Set<String>();
        setUserId.addAll(listUserId);
        listUserId.clear();
        listUserId.addAll(setUserId);
        List<ReturnOrder> listUpdatedRetOrder = new List<ReturnOrder>();
        Integer userIndex = 0;
        /*if(!listGrpId.isEmpty()){
           for(Integer i=0;i < listGrpId.size();i++){
            System.debug(listGrpId[i].substring(0,3));
            if( listGrpId[i].substring(0,3) == '005'){
                listUserId.add(listGrpId[i]);
                listGrpId.remove(i);
            }
        } 
        }
        for(GroupMember grpMem : [Select Id,UserOrGroupId from GroupMember where groupId IN:listGrpId]){
            listUserId.add(grpMem.UserOrGroupId);
        }*/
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
        return null;
    }
    public class FlowInput{
        
        @InvocableVariable
        public List<String> userIds;
        
        @InvocableVariable
        public List<String> recordIds;
    }
    public class FlowOutput{
        
        @InvocableVariable
        public List<String> recordIds;
    }
}
trigger returnOrder on ReturnOrder (after insert,after update) {
    public static Set<Id> groupUserIds = new Set<Id>();
    if(trigger.isAfter && trigger.isUpdate){
        Group IntegrationPGroup = [SELECT Id FROM Group WHERE developername = 'Integration_Users' AND Type = 'Regular' LIMIT 1];
        if (IntegrationPGroup != null) {
                // Get the list of User Ids in the Public Group
                List<GroupMember> groupMembers = [SELECT UserOrGroupId FROM GroupMember WHERE GroupId = :IntegrationPGroup.Id];
                
                for (GroupMember gm : groupMembers) {
                    groupUserIds.add(gm.UserOrGroupId);
                }
        }
        List<ReturnOrder> listSR = new List<ReturnOrder>();
        
        for(ReturnOrder obj: Trigger.new){
          if (!groupUserIds.contains((Id)obj.get('LastModifiedbyId'))) {  
                listSR.add(obj);
            }
        }
        if(listSR.size()>0){
            platformEventsTriggerHelper.captureSendtoEpicor(listSR,Trigger.oldMap);
            
        }
    }
}
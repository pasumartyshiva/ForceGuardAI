trigger serviceResourceTrigger on ServiceResource (after insert, after update) {
    List<ServiceResource> listSR = new List<ServiceResource>();
    Map<id,Boolean> MapBlankUpdates = new Map<id,Boolean>();
    public static Set<Id> groupUserIds = new Set<Id>();
     // Retrieve Integration User from Custom Metadata
    Environment_Variables__mdt objEV = Environment_Variables__mdt.getInstance('IntegrationUser');
    Group IntegrationPGroup = [SELECT Id FROM Group WHERE developername = 'Integration_Users' AND Type = 'Regular' LIMIT 1];
	if (IntegrationPGroup != null) {
            // Get the list of User Ids in the Public Group
            List<GroupMember> groupMembers = [SELECT UserOrGroupId FROM GroupMember WHERE GroupId = :IntegrationPGroup.Id];
            for (GroupMember gm : groupMembers) {
                groupUserIds.add(gm.UserOrGroupId);
            }
    }
    
    // Check if any record's LastModifiedById matches a user in the public group
    for(ServiceResource objSr : Trigger.new) {
       if (!groupUserIds.contains(objSr.LastModifiedById)) {
            listSR.add(objSr); 
        }
    }
    
    
    if(trigger.isAfter && trigger.isUpdate){
               
        if(listSR.size()>0){
            platformEventsTriggerHelper.captureAndPublishChangesonInsert('ServiceResource',listSR);
        }
        
    }
    
}
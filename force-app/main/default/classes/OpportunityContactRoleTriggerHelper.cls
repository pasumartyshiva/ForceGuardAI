public class OpportunityContactRoleTriggerHelper {
    
    Public Static void preventDuplicate(List<OpportunityContactRole> ListOCR){
        Set<Id> opportunityIds = new Set<Id>();
        Set<Id> contactIds = new Set<Id>();
        
        for (OpportunityContactRole ocr : ListOCR) {
            opportunityIds.add(ocr.OpportunityId);
            contactIds.add(ocr.ContactId);
        }
        
        // Query existing Opportunity Contact Roles related to the same Opportunity and Contact
        List<OpportunityContactRole> existingRoles = [SELECT Id, OpportunityId, ContactId 
                                                      FROM OpportunityContactRole 
                                                      WHERE OpportunityId IN :opportunityIds 
                                                      AND ContactId IN :contactIds];
        
        Map<String, OpportunityContactRole> existingRoleMap = new Map<String, OpportunityContactRole>();
        for (OpportunityContactRole existingRole : existingRoles) {
            String oppid =existingRole.OpportunityId;
            String conID=existingRole.ContactId;
            String OppConId =oppid+conID;
            existingRoleMap.put(OppConId, existingRole);
        }
        
        for (OpportunityContactRole ocr : ListOCR) {
            String oppid =ocr.OpportunityId;
            String conID=ocr.ContactId;
            String key =oppid+conID;
            OpportunityContactRole existingRole = existingRoleMap.get(key);
            if (existingRole != null && (Trigger.isInsert || (Trigger.isUpdate && existingRole.Id != ocr.Id))) {
                ocr.addError('Duplicate Opportunity Contact Role is not allowed.');
            }
        }
        
    }
}
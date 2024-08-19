/**
 * SendNotesToBrightree class provides methods for applying task type overrides and sending notes to Brightree.
 */
public class SendNotesToBrightree {
    
    /**
     * applyTaskTypeOverrides method applies task type overrides based on related cases' service types.
     * 
     * @param tasks The list of Task records for which task type overrides need to be applied.
     */
    public static void applyTaskTypeOverrides(List<Task> tasks) {
        
        Set<String> types = new Set<String>();
        Set<String> relatedCasesIds = new Set<String>();
        for (Task taskRec : tasks) {
            types.add(taskRec.Type);
            relatedCasesIds.add(taskRec.WhatId);
        }

        Map<Id, Case> relatedCases = new Map<Id, Case>([
            SELECT Id, Service_Type__c
            FROM Case
            WHERE Id IN :relatedCasesIds
        ]);
        
        Map<String, Map<String, TaskTypeMapping>> mappings_SF_ByServiceType = TaskTypeMapping.getMappings_SF_ByServiceType();
        Map<String, Map<String, TaskTypeMapping>> mappings_BT_ByServiceType = TaskTypeMapping.getMappings_BT_ByServiceType();

        for (Task taskRec : tasks) {
            String caseServiceType = relatedCases.get(taskRec.WhatId)?.Service_Type__c;
            Map<String, TaskTypeMapping> mappings_SF = TaskTypeMapping.getApplicableMappings(mappings_SF_ByServiceType, caseServiceType);
            Map<String, TaskTypeMapping> mappings_BT = TaskTypeMapping.getApplicableMappings(mappings_BT_ByServiceType, caseServiceType);

            Boolean isMapped_SF = mappings_SF.containsKey(taskRec.Type);
            Boolean isMapped_BT = mappings_BT.containsKey(taskRec.Type);

            if (String.isNotEmpty(taskRec.Type)) {       
                if (isMapped_SF) {
                    TaskTypeMapping mapping = mappings_SF.get(taskRec.Type);
                        taskRec.Subject = mapping.subject;
                        taskRec.Priority = mapping.priority;
                        taskRec.State__c = mapping.state;
                        taskRec.Status = mapping.status;
                        // TYPE ADDED BY LUAN (02/05/2024);
                    taskRec.Assigned_To__c = mapping.assignedTo;

                // ELSE IF ADDED BY LUAN (02/05/2024);
                } else if (isMapped_BT) {
                    TaskTypeMapping mapping = mappings_BT.get(taskRec.Type);
                        taskRec.Subject = mapping.subject;
                        taskRec.Priority = mapping.priority;
                        taskRec.State__c = mapping.state;
                        taskRec.Status = mapping.status;
                        // Invert Logic
                        taskRec.Type = mapping.label;
                    taskRec.Assigned_To__c = mapping.assignedTo;
                }
            }
        }
    }
    
    /**
     * sendNotesToBrightree method sends notes to Brightree using a specified event type.
     * 
     * @param newTaskRecords The list of Task records containing notes to be sent to Brightree.
     * @param eventType The event type to be associated with the notes when sent to Brightree.
     */ 
    public static void sendNotesToBrightree(List<Task> newTaskRecords, String eventType) { 
        BrightreeEventsCreatorContext eventsCreatorContext = new BrightreeEventsCreatorContext();
        eventsCreatorContext.setStrategy(new BrightreeEventsCreatorTasksImpl(eventType));
        eventsCreatorContext.sendEvents(newTaskRecords);
    }
}
/**
 * TasksService class provides methods for task-related operations, including task creation and transformation.
 */
public with sharing class TasksService {
    
    private static TasksService instance;

    /**
     * Constructor for the TasksService class.
     */
    private TasksService () {}

    /**
     * getInstance method returns the instance of the TasksService class.
     * 
     * @return The instance of the TasksService class.
     */
    public static TasksService getInstance() {
        if (instance == null) {
            instance = new TasksService();
        }
        return instance;
    }

    /**
     * BenefitsClauseParams inner class represents the parameters required to create a task based on member plan information.
     */
    public class BenefitsClauseParams {
        public String memberPlan;
        public String payer;
        public String verifiedVia;
        public String serviceType;
        public String caseId;
        public String caseContactId;
        public String inNetworkBenefits;
        public String outOfNetworkBenefits;
        public String callRef;
        public String contact;
        public String po;
        public String effectiveFrom;
        public String effectiveTo;
        public Decimal coversAt;
    }

    /**
     * createTaskBasedOnMemberPlan method creates a task based on the provided member plan parameters.
     * 
     * @param params The parameters required to create the task.
     * @return The created task based on the member plan information.
     */
    public Task createTaskBasedOnMemberPlan(BenefitsClauseParams params) {
        Id recordTypeId = params.serviceType == 'LifeVest' ?  
            Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Reimbursement_LV').getRecordTypeId() :
            Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Reimbursement_Tasks').getRecordTypeId();
        Task newTask = new Task (
            OwnerId = UserInfo.getUserId(),
            Priority = 'Low',
            RecordTypeId = recordTypeId,
            Status = 'Locked',
            Type = 'Benefits Verification',
            WhatId = params.caseId,
            WhoId = params.caseContactId
        );
        switch on params.memberPlan {
            when 'Medicare' {
                newTask.Description = 
                    params.memberPlan + ': ' + '\n' +
                    'Payer:  ' + params.payer + '\n' +
                    'Covers At:  ' + params.coversAt + '\n' +
                    'Verified Via: ' + params.verifiedVia;
            }
            when 'Commercial', 
                'Medicare Replacement',
                'Medicare Supplement',
                'HPA (Hospital Payment Agreement)' {
                newTask.Description = 
                    params.memberPlan + ': ' + '\n' +
                    'Payer:  ' + params.payer + '\n' +
                    'Covers At:  ' + params.coversAt + '\n' +
                    'Reference Number:  ' + params.callRef;
            }
            when 'Medicaid' {
                newTask.Description = 
                    params.memberPlan + ': ' + '\n' +
                    'Payer: ' + params.payer + '\n' +
                    'Covers At:  ' + params.coversAt + '\n' +
                    'Contact: ' + params.contact + '\n' +
                    'Reference: ' + params.callRef;
            }
            when else {
                return null;
            }
        }
        return newTask;
    }

    /**
     * tasksWithEnumsAsMap method transforms a list of Task records into a list of maps with enumerated values based on the service type.
     * 
     * @param tasks The list of Task records to transform.
     * @param serviceType The service type used for transformation.
     * @return The list of maps with enumerated values based on the service type.
     */
    public static List<Map<String, Object>> tasksWithEnumsAsMap(List<Task> tasks, String serviceType) {
        List<Map<String, Object>> result = new List<Map<String, Object>>();
        for (Task task : tasks) {
            result.add(taskWithEnumsAsMap(task, serviceType));
        }

        return result;
    }

    /**
     * taskWithEnumsAsMap method transforms a Task record into a map with enumerated values based on the service type.
     * 
     * @param task The Task record to transform.
     * @param serviceType The service type used for transformation.
     * @return The map with enumerated values based on the service type.
     */
    public static Map<String, Object> taskWithEnumsAsMap(Task task, String serviceType) {
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(task));

        result.put('Status', serviceType == 'LifeVest' ? 
            TaskTypeMapping.getStatusEnum(task.Status)?.LV_Value__c : 
            TaskTypeMapping.getStatusEnum(task.Status)?.CDx_Value__c);

        result.put('Priority', serviceType == 'LifeVest' ? 
            TaskTypeMapping.getPriorityEnum(task.Priority)?.LV_Value__c : 
            TaskTypeMapping.getPriorityEnum(task.Priority)?.CDx_Value__c);

        result.put('State__c', serviceType == 'LifeVest' ? 
            TaskTypeMapping.getStateEnum(task.State__c)?.LV_Value__c : 
            TaskTypeMapping.getStateEnum(task.State__c)?.CDx_Value__c);

        return result;
    }



    public static List<Task> generateBTIntegrationTasks(List<Task> tasks) {

        Set<String> relatedCasesIds = new Set<String>();
        for (Task t : tasks) {
            relatedCasesIds.add(t.WhatId);
        }

        Map<Id, Case> mapCases = new Map<Id, Case>([
            SELECT Id, Service_Type__c
            FROM Case
            WHERE Id IN :relatedCasesIds
        ]);

        return generateBTIntegrationTasks(tasks, mapCases);
    }

    public static List<Task> generateBTIntegrationTasks(List<Task> tasks, Map<Id, Case> mapCases) {
        List<Task> tasksToReturn = new List<Task>();

        // INITIALIZE MAPPING BY SERVICE TYPE
        Map<String, Map<String, TaskTypeMapping>> mappings_SF_ByServiceType = TaskTypeMapping.getMappings_SF_ByServiceType();

        for (Task taskRec : tasks) {
            String caseServiceType = mapCases.get(taskRec.WhatId)?.Service_Type__c;

            Map<String, TaskTypeMapping> mappings_SF = TaskTypeMapping.getApplicableMappings(mappings_SF_ByServiceType, caseServiceType);

            // WHAT TO DO IF TASK TYPE VALUE IS NOT MAPPED?
            Boolean isMapped_SF = mappings_SF.containsKey(taskRec.Type);
            if (isMapped_SF) {
                TaskTypeMapping mapping = mappings_SF.get(taskRec.Type);
                    taskRec.Subject             = mapping.subject;
                    taskRec.Priority            = mapping.priority;
                    taskRec.State__c            = mapping.state;
                    taskRec.Status              = mapping.status;
                    taskRec.Type                = mapping.type;
                    taskRec.Assigned_To__c      = mapping.assignedTo;
                tasksToReturn.add(taskRec);
            } else {
                // JUST TO AVOID MISSING TASKS ON RETURN.
                tasksToReturn.add(taskRec);
            }
        }

        return tasksToReturn;
    }
}
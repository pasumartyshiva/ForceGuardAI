public with sharing class TaskTypeMapping {
    public String id;
    public String label;
    public String assignedTo;
    public String priority;
    public String state;
    public String status;
    public String subject;
    public String type;
    public String taskType;

    private static Map<String, TaskTypeMapping> mappingsCDx_SF {get {
        Map<String, TaskTypeMapping> mappings = new Map<String, TaskTypeMapping>();
        for (Task_Type_Mapping__mdt mapping : Task_Type_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, new TaskTypeMapping(mapping));
        }
        return mappings;
    } set;}

    private static Map<String, TaskTypeMapping> mappingsLV_SF {get {
        Map<String, TaskTypeMapping> mappings = new Map<String, TaskTypeMapping>();
        for (Task_Type_Mapping_LV__mdt mapping : Task_Type_Mapping_LV__mdt.getAll().values()) {
            mappings.put(mapping.Label, new TaskTypeMapping(mapping));
        }
        return mappings;
    } set;}

    private static Map<String, TaskTypeMapping> mappingsCDx_BT {get {
        Map<String, TaskTypeMapping> mappings = new Map<String, TaskTypeMapping>();
        for (Task_Type_Mapping__mdt mapping : Task_Type_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Type__c, new TaskTypeMapping(mapping));
        }
        return mappings;
    } set;}

    private static Map<String, TaskTypeMapping> mappingsLV_BT {get {
        Map<String, TaskTypeMapping> mappings = new Map<String, TaskTypeMapping>();
        for (Task_Type_Mapping_LV__mdt mapping : Task_Type_Mapping_LV__mdt.getAll().values()) {
            mappings.put(mapping.Type__c, new TaskTypeMapping(mapping));
        }
        return mappings;
    } set;}

    private TaskTypeMapping(Task_Type_Mapping__mdt mapping) {
        id = mapping.Id;
        label = mapping.Label;
        assignedTo = mapping.Assigned_To__c;
        priority = mapping.Priority__c;
        state = mapping.State__c;
        status = mapping.Status__c;
        subject = mapping.Subject__c;
        type = mapping.Type__c;
    }

    private TaskTypeMapping(Task_Type_Mapping_LV__mdt mapping) {
        id = mapping.Id;
        label = mapping.Label;
        assignedTo = mapping.Assigned_To__c;
        priority = mapping.Priority__c;
        state = mapping.State__c;
        status = mapping.Status__c;
        subject = mapping.Subject__c;
        type = mapping.Type__c;
        taskType = mapping.Task_Type__c;
    }

    public static Map<String, TaskTypeMapping> getMappings(String serviceType) {
        System.debug('called mappings');
        return serviceType != null && serviceType.contains('LifeVest') ? mappingsLV_SF : mappingsCDx_SF;
    }

    public static Map<String, TaskTypeMapping> getMappings_BT(String serviceType) {
        return serviceType != null && serviceType.contains('LifeVest') ? mappingsLV_BT : mappingsCDx_BT;
    }

    /* 
    // THIS IS AN OPTIMIZED APPLICATION OF GETMAPPINGS;
    // IT WILL RETURN A MAP OF MAPPINGS BASED ON CASE SERVICE TYPE.
    */
    public static Map<String, Map<String, TaskTypeMapping>> getMappings_SF_ByServiceType() {
        Map<String, Map<String, TaskTypeMapping>> mapToReturn = new Map<String, Map<String, TaskTypeMapping>>();
            mapToReturn.put('LifeVest', mappingsLV_SF);
            mapToReturn.put('Other', mappingsCDx_SF);
        return mapToReturn;
    }

    public static Map<String, Map<String, TaskTypeMapping>> getMappings_BT_ByServiceType() {
        Map<String, Map<String, TaskTypeMapping>> mapToReturn = new Map<String, Map<String, TaskTypeMapping>>();
            mapToReturn.put('LifeVest', mappingsLV_BT);
            mapToReturn.put('Other', mappingsCDx_BT);
        return mapToReturn;
    }

    public static Map<String, TaskTypeMapping> getApplicableMappings(Map<String, Map<String, TaskTypeMapping>> servTypeMappings, String serviceType) {
        Boolean isMapped = servTypeMappings.containsKey(serviceType);
        return isMapped ? servTypeMappings.get(serviceType) : servTypeMappings.get('Other');
    }

    private static Map<String, Task_Priority_Mapping__mdt> priorityMappings {get {
        Map<String, Task_Priority_Mapping__mdt> mappings = new Map<String, Task_Priority_Mapping__mdt>();
        for (Task_Priority_Mapping__mdt mapping : Task_Priority_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}

    public static Task_Priority_Mapping__mdt getPriorityEnum(String taskPriority) {
        return priorityMappings.get(taskPriority);
    }

    private static Map<String, Task_State_Mapping__mdt> stateMappings {get {
        Map<String, Task_State_Mapping__mdt> mappings = new Map<String, Task_State_Mapping__mdt>();
        for (Task_State_Mapping__mdt mapping : Task_State_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}

    public static Task_State_Mapping__mdt getStateEnum(String taskState) {
        return stateMappings.get(taskState);
    }

    private static Map<String, Task_Status_Mapping__mdt> statusMappings {get {
        Map<String, Task_Status_Mapping__mdt> mappings = new Map<String, Task_Status_Mapping__mdt>();
        for (Task_Status_Mapping__mdt mapping : Task_Status_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}

    public static Task_Status_Mapping__mdt getStatusEnum(String taskStatus) {
        return statusMappings.get(taskStatus);
    }
}
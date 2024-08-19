public class CaseMappings {
    
    public static Map<String, Case_RRI_Department_Mapping__mdt> departmentAndRRILabelsToMappings {get {
        Map<String, Case_RRI_Department_Mapping__mdt> mappings = new Map<String, Case_RRI_Department_Mapping__mdt>();
        for (Case_RRI_Department_Mapping__mdt mapping : Case_RRI_Department_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}

    public static Map<String, Case_Workstation_Status_Mapping__mdt> workstationStatusLabelsToMappings {get {
        Map<String, Case_Workstation_Status_Mapping__mdt> mappings = new Map<String, Case_Workstation_Status_Mapping__mdt>();
        for (Case_Workstation_Status_Mapping__mdt mapping : Case_Workstation_Status_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}

    public static Map<String, WIP_State_Mapping__mdt> wipStateLabelsToMappings {get {
        Map<String, WIP_State_Mapping__mdt> mappings = new Map<String, WIP_State_Mapping__mdt>();
        for (WIP_State_Mapping__mdt mapping : WIP_State_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}
    
}
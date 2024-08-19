public class CarePreauthMappings {
    
    public static Map<String, Care_Auth_Authorization_Outcome_Mapping__mdt> authStatusLabelsToMappings {get {
        Map<String, Care_Auth_Authorization_Outcome_Mapping__mdt	> mappings = new Map<String, Care_Auth_Authorization_Outcome_Mapping__mdt>();
        for (Care_Auth_Authorization_Outcome_Mapping__mdt mapping : Care_Auth_Authorization_Outcome_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}
    
}
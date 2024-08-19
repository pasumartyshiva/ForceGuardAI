public class AccountMappings {
    
    public static Map<String, Account_Gender_Mapping__mdt> genderLabelsToMappings {get {
        Map<String, Account_Gender_Mapping__mdt> mappings = new Map<String, Account_Gender_Mapping__mdt>();
        for (Account_Gender_Mapping__mdt mapping : Account_Gender_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}
    
}
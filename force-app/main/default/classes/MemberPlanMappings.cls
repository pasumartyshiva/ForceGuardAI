/**
 * This class provides mappings for different Member Plan objects.
 */
public class MemberPlanMappings {
    
    /**
     * Get the mappings of payor level labels to Member_Plan_Payor_Level_Mapping__mdt records.
     */
    public static Map<String, Member_Plan_Payor_Level_Mapping__mdt> payorLevelLabelsToMappings {get {
        Map<String, Member_Plan_Payor_Level_Mapping__mdt> mappings = new Map<String, Member_Plan_Payor_Level_Mapping__mdt>();
        for (Member_Plan_Payor_Level_Mapping__mdt mapping : Member_Plan_Payor_Level_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}

    /**
     * Get the mappings of relationship labels to Member_Plan_Relationship_Mapping__mdt records.
     */
    public static Map<String, Member_Plan_Relationship_Mapping__mdt> relationshipLabelsToMappings {get {
        Map<String, Member_Plan_Relationship_Mapping__mdt> mappings = new Map<String, Member_Plan_Relationship_Mapping__mdt>();
        for (Member_Plan_Relationship_Mapping__mdt mapping : Member_Plan_Relationship_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}

    /**
     * Get the mappings of bill to type labels to Member_Plan_Bill_To_Type_Mapping__mdt records.
     */
    public static Map<String, Member_Plan_Bill_To_Type_Mapping__mdt> billToTypeLabelsToMappings {get {
        Map<String, Member_Plan_Bill_To_Type_Mapping__mdt> mappings = new Map<String, Member_Plan_Bill_To_Type_Mapping__mdt>();
        for (Member_Plan_Bill_To_Type_Mapping__mdt mapping : Member_Plan_Bill_To_Type_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}

    /**
     * Get the mappings of bill to type labels to Member_Plan_Coverage_Sheet_Type_Mapping__mdt records.
     */
    public static Map<String, Member_Plan_Coverage_Sheet_Type_Mapping__mdt> coverageSheetTypeLabelsToMappings {get {
        Map<String, Member_Plan_Coverage_Sheet_Type_Mapping__mdt> mappings = new Map<String, Member_Plan_Coverage_Sheet_Type_Mapping__mdt>();
        for (Member_Plan_Coverage_Sheet_Type_Mapping__mdt mapping : Member_Plan_Coverage_Sheet_Type_Mapping__mdt.getAll().values()) {
            mappings.put(mapping.Label, mapping);
        }
        return mappings;
    } set;}
    
}
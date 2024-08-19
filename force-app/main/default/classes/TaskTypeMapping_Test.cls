@IsTest
public class TaskTypeMapping_Test {
    
    @IsTest
    static void getMappingsTest(){
        
        Test.startTest();
        Map<String, TaskTypeMapping> result = TaskTypeMapping.getMappings('service type');
        Map<String, TaskTypeMapping> resultLV = TaskTypeMapping.getMappings('LifeVest');
        Test.stopTest();
        Assert.isNotNull(result);
        Assert.isNotNull(resultLV);
    }

    @IsTest
    static void getPriorityEnumTest(){
        Test.startTest();
        Task_Priority_Mapping__mdt result = TaskTypeMapping.getPriorityEnum('None');
        Test.stopTest();
        Assert.isNotNull(result, 'result shouldn\'t be null.');
    }

    @IsTest
    static void getStateEnumTest(){
        Test.startTest();
        Task_State_Mapping__mdt result = TaskTypeMapping.getStateEnum('None');
        Test.stopTest();
        Assert.isNotNull(result, 'result shouldn\'t be null.');
    }
    
    @IsTest
    static void getStatusEnumTest(){
        Test.startTest();
        Task_Status_Mapping__mdt result = TaskTypeMapping.getStatusEnum('None');
        Test.stopTest();
        Assert.isNotNull(result, 'result shouldn\'t be null.');
    }


    @IsTest
    static void getNewMethodsTest(){

        // INITIALIZE MAPPING BY SERVICE TYPE
        Map<String, Map<String, TaskTypeMapping>> mappings_SF_ByServiceType = TaskTypeMapping.getMappings_SF_ByServiceType();
        Map<String, Map<String, TaskTypeMapping>> mappings_BT_ByServiceType = TaskTypeMapping.getMappings_BT_ByServiceType();

        Map<String, TaskTypeMapping> mappings_SF_Other = TaskTypeMapping.getApplicableMappings(mappings_SF_ByServiceType, 'bla bla bla');
        Assert.isNotNull(mappings_SF_Other, 'result shouldn\'t be null.');

        Map<String, TaskTypeMapping> mappings_SF_LifeVest = TaskTypeMapping.getApplicableMappings(mappings_SF_ByServiceType, 'LifeVest');
        Assert.isNotNull(mappings_SF_LifeVest, 'result shouldn\'t be null.');

        Map<String, TaskTypeMapping> mappings_BT_Other = TaskTypeMapping.getApplicableMappings(mappings_BT_ByServiceType, 'bla bla bla');
        Assert.isNotNull(mappings_BT_Other, 'result shouldn\'t be null.');

        Map<String, TaskTypeMapping> mappings_BT_LifeVest = TaskTypeMapping.getApplicableMappings(mappings_BT_ByServiceType, 'LifeVest');
        Assert.isNotNull(mappings_BT_LifeVest, 'result shouldn\'t be null.');
    }

}
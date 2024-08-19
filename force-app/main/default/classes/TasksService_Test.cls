@IsTest
public class TasksService_Test {
    
    @IsTest
    static void createTaskBasedOnMemberPlanTest(){
        TasksService.BenefitsClauseParams params = new TasksService.BenefitsClauseParams();
        params.payer = 'payer';
        params.verifiedVia = 'verifiedVia';
        params.serviceType = 'serviceType';
        params.inNetworkBenefits = 'inNetworkBenefits';
        params.outOfNetworkBenefits = 'outOfNetworkBenefits';
        params.callRef = 'callRef';
        params.contact = 'contact';
        params.po = 'po';
        params.effectiveFrom = 'effectiveFrom';
        params.effectiveTo = 'effectiveTo';
        TasksService instance = TasksService.getInstance();
        LisT<String> memberPlans = new List<String> {
            'Medicare', 'Commercial', 'Medicare Replacement', 'Medicare Supplement', 'Medicaid', 'HPA (Hospital Payment Agreement)', 'no member plan'
        };
        Test.startTest();
        try {
            for (String memberPlan : memberPlans) {
                params.memberPlan = memberPlan;
                instance.createTaskBasedOnMemberPlan(params);
            }
        } catch (Exception e) {
            Assert.fail(e.getMessage());
        }
        Test.stopTest();
        
    }

}
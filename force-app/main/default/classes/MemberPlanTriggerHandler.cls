public class MemberPlanTriggerHandler {
    
    public static void updateCaseRecords(List<MemberPlan> newRec){
        Set<Id> actIds= new Set<Id>();
        List<Case> caseList=new List<Case>();
        for(MemberPlan mpRec:newRec){
            if(mpRec.Name!='Payor Add Pending' && mpRec.PrimarySecondaryTertiary=='Primary'){
                actIds.add(mpRec.MemberId);
            }
        }
        if(!actIds.isEmpty()){
            List<Case> csRes=[SELECT Id,AccountId FROM Case WHERE AccountId IN :actIds and isclosed=false];
            if(!csRes.isEmpty()){
                for(Case csRec:csRes){
                    csRec.Valid_Patient_Insurance_Name__c=true;
                    caseList.add(csRec);
                }
            }
        }
        if(!caseList.isEmpty()){
            update caseList;
        }
    }
    
}
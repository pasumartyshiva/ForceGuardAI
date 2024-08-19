public class FetchLosingAccountDetails {
    @InvocableMethod(label='Get Account ZNumber' description='Returns the ZNumber of Losing Account')
    public static void getAccountZNumber(List<FlowInputVariable> accIds) {
        Map<String, String> losingAccountToWinningAccount = new Map<String, String>();
        List<MemberPlan> planToDeleteList = new List<MemberPlan>();
        Set<String> loosingAccIdSet = new Set<String>();
        
        for(FlowInputVariable fip : accIds){
            losingAccountToWinningAccount.put(fip.losingAccountId,fip.winningAccountId);
        }
        //fetching losing account details
        List<Account> accounts = [SELECT Id, ZNumber__c , Merged_ZNumbers__c
                                  FROM Account 
                                  WHERE Id in :losingAccountToWinningAccount.keySet() and IsDeleted = TRUE ALL ROWS];
        
        Map<String, String> winningAccountToZnumber = new Map<String, String>();
        //adding winning account their lost ZNumbers
        for(Account acc : accounts){
            loosingAccIdSet.add(acc.Id);
            String finalZnumber = String.isNotBlank(acc.Merged_ZNumbers__c)?acc.Merged_ZNumbers__c:'';
            finalZnumber+= (String.isNotBlank(acc.Merged_ZNumbers__c) && (String.isNotBlank(acc.ZNumber__c))) ? ', ':'';
            finalZnumber+=(String.isNotBlank(acc.ZNumber__c)?acc.ZNumber__c:'');
            if(winningAccountToZnumber.containsKey(losingAccountToWinningAccount.get(acc.Id))) {
                String previousZNumber = winningAccountToZnumber.get(losingAccountToWinningAccount.get(acc.Id));
                winningAccountToZnumber.put(losingAccountToWinningAccount.get(acc.Id), (String.isNotBlank(previousZNumber) ? previousZNumber + ', ' : '') + finalZnumber);
            } else {
                winningAccountToZnumber.put(losingAccountToWinningAccount.get(acc.Id), finalZnumber);
            }
        }
        List<Account> accountsToUpdate = new List<Account>();
        //assigning Losing Znumbers to winning Account
        for(Account acc : [SELECT Id, ZNumber__c, Merged_ZNumbers__c FROM Account WHERE Id in :winningAccountToZnumber.keySet()]){
            if(winningAccountToZnumber.containsKey(acc.Id)){
                acc.Merged_ZNumbers__c=String.isBlank(acc.Merged_ZNumbers__c)?winningAccountToZnumber.get(acc.Id) : acc.Merged_ZNumbers__c + ', ' + winningAccountToZnumber.get(acc.Id);
                acc.Merged_DateTime__c=datetime.now();
                accountsToUpdate.add(acc);
            }
        }
        
        if(loosingAccIdSet != null && !loosingAccIdSet.isEmpty()){
            for(MemberPlan mp: [select Id from MemberPlan where Account_Id_Text__c IN :loosingAccIdSet]){
                planToDeleteList.add(mp);
            }
        }
        
        //updating Account
        if(!accountsToUpdate.isEmpty()){
            update accountsToUpdate;
        }
        
        if(!planToDeleteList.isEmpty()){
            delete planToDeleteList;
        }       
        
    }
    public class FlowInputVariable{
        @InvocableVariable
        public String losingAccountId;
        @InvocableVariable
        public String winningAccountId;
    }
}
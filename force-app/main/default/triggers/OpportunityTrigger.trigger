trigger OpportunityTrigger on Opportunity (after update) {
    set<Id>accountIds = new Set<Id>();
    for(Opportunity opp : Trigger.New){
        if(opp.StageName == 'Closed Won'){
            accountIds.add(opp.AccountId);
        }
    }
    
    Map<Id, Integer>oppMap = new Map<Id,Integer>();
    for(AggregateResult ar : [Select AccountId accId, count(Id) total From Opportunity Where AccountId IN :accountIds AND StageName = 'Closed Won' Group By AccountId]){
        oppMap.put((Id)ar.get('accId'), (Integer)ar.get('total'));
    }
    
    List<Account>accountsToUpdate = new List<Account>();
    for (Id accId : oppMap.keySet()) {
        accountsToUpdate.add(new Account(
            Id = accId,
            Total_Won_Opportunities__c = oppMap.get(accId)
        ));
    }
    
    if (!accountsToUpdate.isEmpty()) {
        update accountsToUpdate;
    }
}
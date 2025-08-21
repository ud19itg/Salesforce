trigger AccountCustomerStatus on Account (after update) {
    Set<Id> churnedAccountIds = new Set<Id>();
    
    for(Account acc : Trigger.New){
        
        if(acc.Customer_Status__c == 'Churned'){
             churnedAccountIds.add(acc.Id);
        }
    }
    if(!churnedAccountIds.isEmpty()){
        List<Contact> contactsToUpdate = [SELECT Id, Status__c FROM Contact WHERE AccountId IN :churnedAccountIds AND Status__c !='Inactive'];
        
        for(Contact con : contactsToUpdate){
            con.status__c = 'Inactive';
        }
        if(!contactsToUpdate.isEmpty()){
            update contactsToUpdate;
        }
    }

}
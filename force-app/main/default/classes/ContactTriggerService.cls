public class ContactTriggerService {
    
    public static void updateAccountandContacts(List<Contact>conList){
        Set<Id>accountIds = new Set<Id>();
        for(Contact con : conList){
            if(con.AccountId != null){
                accountIds.add(con.AccountId);
            }
        }
        
        if(!accountIds.isEmpty()){
            updateAccountandContactsAsync(accountIds);
        }
    }
    
    public static void updateAccountandContactsAsync(Set<Id>accountIds){
        Map<Id, Integer> contactMap = new Map<Id, Integer>();
        for(AggregateResult ar: [Select AccountId, Count(ID) conCount From Contact WHERE AccountId in : accountIds Group by AccountId ]){
            contactMap.put((ID)ar.get('AccountId'), (Integer)ar.get('conCount'));
        }
        
        
        
        List<Account>accountToUpdate = new List<Account>();
        for(Id accId : accountIds){
           //Account acc = [Select Id, Number_Of_Contacts__c from Account WHERE Id =: accId ];
             Account acc = new Account(Id = accId);
             acc.Number_Of_Contacts__c = contactMap.containsKey(accId) ? contactMap.get(accId) : 0 ;
            //acc.Number_Of_Contacts_c =(acc.Number_Of_Contactsc == 0 ? 1 : acc.Number_Of_Contacts_c) + 1;
            accountToUpdate.add(acc);
        }
        
        if(!accountToUpdate.isEmpty()){
            update accountToUpdate;
        }
    }
}
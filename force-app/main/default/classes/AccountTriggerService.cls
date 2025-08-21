public class AccountTriggerService {
    public static void updateAccountType(List<Account>accList){
        for(Account acc : accList){
            if(acc.Rating == 'Hot'){
                acc.Type = 'Prospect';
            }
            else if(acc.Rating == 'Warm'){
                acc.Type = 'Customer - Channel';
            }
            else if(acc.Rating == 'Cold'){
                acc.Type = 'Technology Partner';
            }
            else{
                acc.Type = 'Other';
            }
        }
    }
    
    public static void createContact(Account acc){
        Contact con = New Contact();
        con.AccountId = acc.Id;
        con.FirstName = 'Primary';
        con.LastName = acc.Name;
        con.Email = 'primary@example.com';
        
        insert con;
    }
    
   public static void updateContactWithAccount(List<Account>accList, Map<Id, Account>accMap){
        Set<Id>accountIds = new Set<Id>();
        for(Account acc : accList){
            Account oldMap = accMap.get(acc.Id);
            
                if(acc.Industry!=null && acc.Industry!=oldMap.Industry && acc.Industry=='Technology'){
                    accountIds.add(acc.Id);
                }
            
        }
        
        if(!accountIds.isEmpty()){
            System.enqueueJob(new ContactQueueable(accountIds));
        }
   }
}
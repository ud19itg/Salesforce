public class AccountTriggerHelper {
    public static void helperBeforeInsert(List<Account>accList){
        
    }
    
    public static void helperAfterInsert(List<Account>accList){
        for(Account acc : accList){
            AccountTriggerService.createContact(acc);
        }
    }
    
    public static void helperBeforeUpdate(List<Account>accList, Map<Id, Account>accMap){
        AccountTriggerService.updateAccountType(accList);
    }
    
    public static void helperAfterUpdate(List<Account>accList, Map<Id, Account>accMap){
        AccountTriggerService.updateContactWithAccount(accList,accMap);
    }
}
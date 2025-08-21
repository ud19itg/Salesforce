public class FutureClassEx {
    @future
    public static void updateAccountType(List<Id> accountIds){
        List<Account>accountsToUpdate = [SELECT Id,Type FROM Account Where Id IN : accountIds];
        
        for(Account acc : accountsToUpdate){
            acc.Type ='Customer';
        }
        update accountsToUpdate;
    }
    

}
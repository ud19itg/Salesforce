public class UpdateAccountRatingBatch implements Database.Batchable<SObject> {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id, Rating FROM Account WHERE Industry = \'Technology\'');
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<Account> accList = (List<Account>) scope;
        for (Account acc : accList) {
            acc.Rating = 'Hot';
        }
        update accList;
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Batch Completed');
    }
}
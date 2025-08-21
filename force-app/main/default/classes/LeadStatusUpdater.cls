global class LeadStatusUpdater implements Database.Batchable<SObject> {

    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Status 
            FROM Lead 
            WHERE Status = 'Open - Not Contacted'
        ]);
    }

    global void execute(Database.BatchableContext bc, List<Lead> leads) {
        List<Lead> leadsToUpdate = new List<Lead>();
        for (Lead l : leads) {
            l.Status = 'Working - Contacted';
            leadsToUpdate.add(l);
        }
        
        if (!leadsToUpdate.isEmpty()) {
            update leadsToupdate;
        }
    }

    global void finish(Database.BatchableContext bc) {
        System.debug('Lead status update completed.');
    }
}
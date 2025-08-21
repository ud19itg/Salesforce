global class UpdateOpportunityStage implements Database.Batchable<SObject> {

    global Database.QueryLocator start(Database.BatchableContext bc) {
       
        return Database.getQueryLocator([
            SELECT Id, StageName, CloseDate 
            FROM Opportunity 
            WHERE StageName = 'Closed Won' 
              AND CloseDate > TODAY
        ]);
    }

    global void execute(Database.BatchableContext BC, List<Opportunity> opps) {
        List<Opportunity> oppsToUpdate = new List<Opportunity>();
        for (Opportunity opp : opps) {
            opp.StageName = 'Perception Analysis';
            oppsToUpdate.add(opp);
        }
        
        if (!oppsToUpdate.isEmpty()) {
            update oppsToupdate;
        }
    } 

    global void finish(Database.BatchableContext bc) {
    
    }
}
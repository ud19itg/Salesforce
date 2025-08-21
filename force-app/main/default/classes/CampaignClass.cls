global class CampaignClass implements Database.Batchable<sobject>, Database.Stateful{
    Integer totalFound = 0;
    Integer totalDeactivated = 0;
    List<String> errors = new List<String>();
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        Date Today = Date.Today();
        return Database.getQueryLocator([SELECT Id, EndDate, isActive From Campaign Where EndDate <:Today and isActive = True]);
    }
    
    global void execute(Database.BatchableContext BC, List<Campaign>scope){
        if (scope.isEmpty()) return;
        totalFound += scope.size();
        List<Campaign> toUpdate = new List<Campaign>();
        for (Campaign c : scope){
            if(c.EndDate != null && c.EndDate <Date.today() && c.IsActive)
                c.IsActive = false;
            toUpdate.add(c);
        }
        if(!toUpdate.isEmpty()){
        Database.SaveResult[]results = Database.update(toupdate, False);
        for(Integer i=0; i<results.size(); i++){
            if(results[i].isSuccess()){
                totalDeactivated++;
            }
            else{
                for(Database.Error err : results[i].getErrors()){
                    errors.add('Campaign Id' + toUpdate [i].Id + ':'+err.getMessage());
                }
            }
        }
    }
    }

    
    global void finish(Database.BatchableContext BC){
        String subject = 'Expired campaign deactivation completed';


        String body = 'Batch Summary: ' + '\n'
            + 'Total Expired active campaigns found: ' + totalFound + '\n'
            + 'Total Campaigns deactivated: ' + totalDeactivated + '\n';
        
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        List<String> address = new List<String>{ 'udit.garg@erpulse.com' };
            mail.setToAddresses(address);
        mail.setSubject(subject);
        mail.setPlainTextBody(body);
        try {
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail });
        } catch (Exception e) {
            System.debug('Failed to send summary email: ' + e.getMessage());
        }
    }
}
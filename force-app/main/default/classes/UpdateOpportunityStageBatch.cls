global class UpdateOpportunityStageBatch implements Database.Batchable<SObject>, Database.Stateful {
    global Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator([SELECT Id, CloseDate, OpportunityStage__c FROM Opportunity WHERE CloseDate !=null]);
    }
    global void execute(Database.BatchableContext bc, List<Opportunity> scope){
        Date todayDate = Date.today();
        
        for(Opportunity opp : scope){
            if(opp.CloseDate < todayDate){
                opp.OpportunityStage__c = 'Closed - Past Due';
                
            }else if (opp.CloseDate == todayDate){
                opp.OpportunityStage__c = 'Closing Today';
                
            }else{
                opp.OpportunityStage__c = 'Open - Future Closing';
            }
        }
        
        if(!scope.isEmpty()){
            update scope;
        }
    }
    global void finish(Database.BatchableContext bc){
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[]{ UserInfo.getUserEmail()});
		mail.setSubject('Update Opportunity Stage Batch Completed');
		mail.setPlainTextBody('The batch job to update OpportunityStage__c has completed successfully.');
        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});        
    }

}
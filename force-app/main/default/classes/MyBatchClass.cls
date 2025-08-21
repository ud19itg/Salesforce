global class MyBatchClass implements Database.Batchable<SObject>, Database.Stateful {
    
    global Integer successCount = 0;
    global Integer failureCount = 0;
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT Id, Name FROM Object__c]);
    }
    
    global void execute(Database.BatchableContext BC, List<Object__c> scope) {
        for (Object__c obj : scope) {
            try {
                // Add logic here (for example: update, calculation, etc.)
                successCount++;
            } catch (Exception e) {
                failureCount++;
            }
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[] { 'udit.garg@erpulse.com' };
        mail.setToAddresses(toAddresses);
        mail.setSubject('Batch Job Completion Report');
        mail.setPlainTextBody('The batch job has completed.\n\nTotal Success Count: ' + successCount + '\nTotal Failure Count: ' + failureCount);
        
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}
global class UpdateLeadFollowUpBatch implements Database.Batchable<SObject>, Database.Stateful {

    List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();

    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        return Database.getQueryLocator([
            SELECT Id, Name, OwnerId, LastModifiedDate, Follow_Up_Date__c, 
                   Owner.Email, Owner.Name 
            FROM Lead 
            WHERE Status = 'Working - Contacted' 
              AND LastModifiedDate < :System.now().addDays(-7)
        ]);
    }

    global void execute(Database.BatchableContext BC, List<Lead> leads) {
        List<Lead> leadsToUpdate = new List<Lead>();

        for (Lead l : leads) {
            l.Follow_Up_Date__c = Date.today().addDays(2);
            leadsToUpdate.add(l);

            if (l.Owner.Email != null) {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setToAddresses(new String[] { l.Owner.Email });
                mail.setSubject('Follow-Up Date Updated for Lead');
                mail.setPlainTextBody('Dear ' + l.Owner.Name + ',\n\nThe Follow-Up Date for Lead "' + l.Name + '" has been updated to ' + l.Follow_Up_Date__c + '.');
                emailsToSend.add(mail);
            }
        }

        if (!leadsToUpdate.isEmpty()) {
            update leadsToUpdate;
        }
    }

    global void finish(Database.BatchableContext BC) {
        if (!emailsToSend.isEmpty()) {
            Messaging.sendEmail(emailsToSend);
        }
    }
}
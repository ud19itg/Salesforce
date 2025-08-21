global class OpportunityCloserBatch implements Database.Batchable<SObject> {

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT Id, Name, CloseDate, Owner.Email, Owner.Name FROM Opportunity WHERE CloseDate = :Date.today()]);
    }

    global void execute(Database.BatchableContext BC, List<opportunity> scope) {
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for (Opportunity opp : scope) {
            if (opp.Owner != null && String.isNotBlank(opp.Owner.Email)) {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setToAddresses(new String[] { opp.Owner.Email });
                mail.setSubject('Your Opportunity Close Date is Today');
                mail.setPlainTextBody(
                    'Dear ' + opp.Owner.Name + ',\n\n' +
                    'This is a reminder that the Opportunity "' + opp.Name + '" has a Close Date of today (' + String.valueOf(opp.CloseDate) + ').\n\n' +
                    'Regards,\nSalesforce System'
                );
                emails.add(mail);
            }
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }

    global void finish(Database.BatchableContext BC) {
        System.debug('OpportunityCloserBatch job finished.');
    }
}
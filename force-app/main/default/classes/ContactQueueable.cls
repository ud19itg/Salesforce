public class ContactQueueable implements Queueable{
    private Set<Id>accountIds;
    
    public ContactQueueable(Set<Id>accountIds){
        this.accountIds = accountIds;
    }
    
    public void execute(QueueableContext context){
        List<Contact>contactsToUpdate = new List<Contact>();
        
        for(Contact con : [Select Id, Name, Title, Account.Industry from Contact Where AccountId In : accountIds]){
            if (con.Account.Industry == 'Technology' && con.Account.Industry == null) {
                con.Title = 'Tech Specialist';
                contactsToUpdate.add(con);
            }
        }
        
        if (!contactsToUpdate.isEmpty()) {
            update contactsToUpdate;
        }
    }
}
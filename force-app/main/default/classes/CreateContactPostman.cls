@RestResource(urlMapping='/createContact/')
global class CreateContactPostman {
    global class ContactRequest{
        public string FirstName;
        public string LastName;
        public string Email;
        public String AccountId;
    }
    @HttpPost
    global static string createContact(){
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        List<ContactRequest> inputs = 
            (List<ContactRequest>) JSON.deserialize(req.requestBody.toString(), List<ContactRequest>.class);
        
        List<Contact>contactToInsert = new List<Contact>();
        Set<Id>accountIds = new Set<Id>();
        
        for(ContactRequest con : inputs){
            Contact c = new contact(
                FirstName=con.FirstName,
                LastName=con.LastName,
                Email=con.Email,
                AccountId = con.AccountId
            );
            contactToInsert.add(c);
            accountIds.add(con.AccountId);
        }
        
        try {
            insert contactToInsert;
        } catch (DmlException de) {
            return 'Error inserting contacts: ' + de.getMessage();
        }
        
        List<Account> accountsToUpdate = new List<Account>();
        for(AggregateResult ar : [Select AccountId, count(Id) total From Contact Where AccountId In :accountIds Group By AccountId]){
            Account acc = new Account();
            acc.Id = (Id)ar.get('AccountId');
            acc.No_of_Contacts__c = (Integer)ar.get('total');
            accountsToUpdate.add(acc);
        }

        if(!accountsToUpdate.isEmpty()){
            update accountsToUpdate;
        }
        
        return 'Contact and Accounts updated successfully';
    }
}
public class ContactController {
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContactList() {
        return [SELECT Id, Name FROM Contact];
    }

    @AuraEnabled(cacheable=true)
    public static Contact getContactDetails(Id contactId) {
        return [SELECT Id, Name, Email, Phone, Title FROM Contact WHERE Id = :contactId];
    }
}
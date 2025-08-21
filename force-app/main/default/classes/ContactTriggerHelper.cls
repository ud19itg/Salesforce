public class ContactTriggerHelper {
    public static void afterInsertHelper(List<Contact>conList){
        ContactTriggerService.updateAccountandContacts(conList);
    }
    
    public static void afterDeleteHelper(List<Contact>conList){
         ContactTriggerService.updateAccountandContacts(conList);
    }
}
trigger ProjectTrigger2 on Project__c (after insert) {
    if (trigger.isInsert){
        ProjectHandler.InsertTask(Trigger.New);
        
    }
    
    

}
trigger ProjectTrigger on Project__c (after insert) {
    List<Task> tasksToInsert = new List<Task>();
    
    for (Project__c proj : Trigger.new){
        Task t = new Task();
        t.WhatId = proj.Id;
        t.Priority = 'Normal';
        t.Status = 'Not Started';
        t.Subject = 'Default Values';
        
        tasksToInsert.add(t);
        
    }
    if(!tasksToInsert.isEmpty()){
        Insert tasksToInsert;
    }
    
	
}
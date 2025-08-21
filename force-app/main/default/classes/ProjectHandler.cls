public class ProjectHandler {
    public static void InsertTask(list<Project__c> projects){
        List<Task> taskToInsert = new List<Task>();
    for(Project__c project : projects){
        task t = new task();
        //t.project__c = project.Id;
        t.subject = 'Default';
        t.Priority = 'Normal';
        taskToInsert.add(t);
        
      
    }
    if(!taskToInsert.isEmpty()){
       insert taskToInsert;
    }
    }

}
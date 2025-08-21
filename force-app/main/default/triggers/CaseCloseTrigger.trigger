trigger CaseCloseTrigger on Case (before insert, before update) {
     for (Case c : Trigger.new) {
       
        if (c.Priority == 'Low' && c.Status != 'Closed') {
            c.Status = 'Closed';
        }
    }
}
trigger LeadSourceTrigger on Lead (before insert) {
    for(Lead l: Trigger.New){
        if(l.LeadSource == null || l.LeadSource == ''){
            l.LeadSource = 'Web';
        }
    }

}
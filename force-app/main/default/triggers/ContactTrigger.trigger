trigger ContactTrigger on Contact (after insert, after delete) {
    if(Trigger.isInsert && Trigger.isAfter){
        ContactTriggerHelper.afterInsertHelper(Trigger.new);
    }
    else if(Trigger.isDelete && Trigger.isAfter){
        ContactTriggerHelper.afterDeleteHelper(Trigger.old);
    }
}
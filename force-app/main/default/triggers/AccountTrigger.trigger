trigger AccountTrigger on Account (before insert, after insert, before update, after update) {
    if(Trigger.isInsert && Trigger.isBefore){
        
    }
    else if(Trigger.isInsert && Trigger.isAfter){
        AccountTriggerHelper.helperAfterInsert(Trigger.new);
    }
    else if(Trigger.isUpdate && Trigger.isBefore){
        AccountTriggerHelper.helperBeforeUpdate(Trigger.new, Trigger.oldMap);
    }
    else if(Trigger.isUpdate && Trigger.isAfter){
        AccountTriggerHelper.helperAfterUpdate(Trigger.new, Trigger.oldMap);
    }
}
global class ScheduleLeadFollowUpBatch implements Schedulable {
    global void execute(SchedulableContext SC) {
        UpdateLeadFollowUpBatch batch = new UpdateLeadFollowUpBatch();
        Database.executeBatch(batch,50);
    }
}
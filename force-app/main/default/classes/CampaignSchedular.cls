global class CampaignSchedular implements Schedulable {
    global void execute(SchedulableContext sc){
        CampaignClass batch = new CampaignClass();
        Database.executeBatch(batch, 100);
    }
}
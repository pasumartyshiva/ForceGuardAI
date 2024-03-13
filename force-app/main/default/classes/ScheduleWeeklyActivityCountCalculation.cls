public class ScheduleWeeklyActivityCountCalculation implements Schedulable {

    public void execute(SchedulableContext sc)
    {
    	WeeklyActivityCountCalculation CalculateActivityCount = new WeeklyActivityCountCalculation();
		Id batchId = Database.executeBatch(CalculateActivityCount);
    }
}
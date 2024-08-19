public without sharing class WorkOrderTriggerHandler {

    public static void onBeforeInsert(List<WorkOrder> newWorkOrders) {
        for (WorkOrder newWorkOrder : newWorkOrders) {
            if (newWorkOrder.CaseId != null && newWorkOrder.WorkTypeId != null) {
                Case workOrderCase = [SELECT Id, MO_Received_Date_Time__c FROM Case WHERE Id = :newWorkOrder.CaseId];
                WorkType workOrderType = [SELECT Id, Name FROM WorkType WHERE Id = :newWorkOrder.WorkTypeId];

                if (workOrderType.Name == 'Fitting' && workOrderCase.MO_Received_Date_Time__c != null) {
                    String convertedTimestamp = workOrderCase.MO_Received_Date_Time__c.format('MM/dd/yyyy HH:mm:ss', 'America/New_York');
                    String dayOfWeek = workOrderCase.MO_Received_Date_Time__c.format('EEEE', 'America/New_York');
                    Date convertedDate = Date.parse(convertedTimestamp.substring(0,10));
                    Integer hourInt = Integer.valueOf(convertedTimestamp.substring(11,13));
                    Integer minuteInt = Integer.valueOf(convertedTimestamp.substring(14,16));

                    Integer daysToAdd = 0;
                    switch on dayOfWeek {
                        when 'Sunday' {
                            daysToAdd = 2;
                        }
                        when 'Saturday' {
                            if (hourInt <= 13 || (hourInt == 14 && minuteInt == 0)) {
                                daysToAdd = 2;
                            } else {
                                daysToAdd = 3;
                            }
                        }
                        when 'Friday' {
                            if (hourInt <= 13 || (hourInt == 14 && minuteInt == 0)) {
                                daysToAdd = 1;
                            } else {
                                daysToAdd = 3;
                            }
                        }
                        when else {
                            if (hourInt <= 13 || (hourInt == 14 && minuteInt == 0)) {
                                daysToAdd = 1;
                            } else {
                                daysToAdd = 2;
                            }
                        }
                    }
                    newWorkOrder.Requires_Fit_By__c = Datetime.newInstanceGmt(convertedDate.addDays(daysToAdd), Time.newInstance(19,0,0,0));
                    newWorkOrder.Due_Date__c = newWorkOrder.Requires_Fit_By__c;
                    newWorkOrder.Anticipated_Discharge_Date__c = newWorkOrder.Requires_Fit_By__c;
                }
            }
        }
    }
}
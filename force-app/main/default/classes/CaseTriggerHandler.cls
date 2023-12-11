public without sharing class CaseTriggerHandler {

    public static void onBeforeInsert(List<Case> newCases) {
        for (Case newCase : newCases) {
            if (newCase.Origin == 'Fitting' && newCase.MO_Received_Date_Time__c != null) {
                String convertedTimestamp = newCase.MO_Received_Date_Time__c.format('MM/dd/yyyy HH:mm:ss', 'America/New_York');
                String dayOfWeek = newCase.MO_Received_Date_Time__c.format('EEEE', 'America/New_York');
                Date convertedDate = Date.parse(convertedTimestamp.substring(0,10));
                Integer hourInt = Integer.valueOf(convertedTimestamp.substring(11,13));

                Integer daysToAdd = 0;
                switch on dayOfWeek {
                    when 'Sunday' {
                        daysToAdd = 2;
                    }
                    when 'Saturday' {
                        if (hourInt <= 14) {
                            daysToAdd = 2;
                        } else {
                            daysToAdd = 3;
                        }
                    }
                    when 'Friday' {
                        if (hourInt <= 14) {
                            daysToAdd = 1;
                        } else {
                            daysToAdd = 3;
                        }
                    }
                    when else {
                        if (hourInt <= 14) {
                            daysToAdd = 1;
                        } else {
                            daysToAdd = 2;
                        }
                    }
                }
                newCase.Requires_Fit_By__c = Datetime.newInstance(convertedDate.addDays(daysToAdd), Time.newInstance(12,0,0,0));
            }
        }
    }
}
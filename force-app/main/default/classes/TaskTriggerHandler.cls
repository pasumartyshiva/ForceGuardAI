public with sharing class TaskTriggerHandler {
    
    // Error messages
    public static final String ERROR_MESSAGE = 'This record is locked for editing.';
    public static final String BEFORE_INSERT_ERROR_MESSAGE = 'A record can\'t be created this long after an event has taken place.';
    public static final String BEFORE_UPDATE_ERROR_MESSAGE = 'A record can\'t be modified this long after an event was scheduled/completed.';
    public static final String BEFORE_DELETE_ERROR_MESSAGE = 'As a result of the extended timeframe, this record is no longer eligible to be deleted';
    public static final String BLOCK_UPDATE_MESSAGE = 'You do not have access to modify this record.';
    public static final String BLOCK_DELETE_MESSAGE = 'You do not have access to delete this record.';
    public static final String EDUCATIONAL_TYPE = 'Educational Opportunity (In-Service)';
    public static List<String>  PRESCRIBER_TYPE{
        get{
            List<String> pt = new List<String>();
            List<Activity_Management_Task_Type_Setting__mdt> allowedTypes = Activity_Management_Task_Type_Setting__mdt.getAll().values();
            for(Activity_Management_Task_Type_Setting__mdt allowedType : allowedTypes){
                pt.add(allowedType.Activity_Type_Name__c);
            }

            return pt;
        }
    }
    //allows us to mock the current date in tests
    @TestVisible static Date today = Date.today();

    // TRIGGER DEFAULT FUNCTIONS -----------------------------------------------
    
    /**
    * @description Default Event Trigger splitting method
    * @author cdellac@penrodsoftware.com | 08-04-2021 
    * @param List<Event> events 
    * @param Boolean isBefore 
    * @param Boolean isInsert 
    * @param Boolean isUpdate 
    * @param Boolean isDelete 
    **/
    public static void beforeTask(List<Task> newTasks, List<Task> oldTasks, Boolean isBefore, Boolean isInsert, Boolean isUpdate, Boolean isDelete) {

        System.debug('add a debug here');
        String userProfileName = getUserProfileName();
        Map<String, String[]> eventSettings = getEventSettings();
        List<String> eduOppProfileNamesSettings = eventSettings.get('Edu Opp Profile');
        String eduOppLimitString = '';
        
        System.debug('add a debug there');

        //edu opp limit decision
        if(eduOppProfileNamesSettings.contains(userProfileName)){
            //this means that's the SSR/AMSS individuals. 
            //
            //Edited on 1/3/22 to fix SSR EO time restriction - EF
            eduOppLimitString = 'Edu Opp Default';
        }
        else{
            //everyone else - they'll use the default settings
            eduOppLimitString = 'Edu Opp Default';
        }

        
        if (isBefore) {
            if (isInsert) {
                beforeInsert(
                    newTasks,
                    eventSettings,
                    userProfileName,
                    eduOppLimitString
                );
            } 
            else if (isUpdate) {
                beforeUpdate(
                    newTasks,
                    oldTasks,
                    eventSettings,
                    userProfileName,
                    eduOppLimitString
                );
            } 
            else if (isDelete) {
                beforeDelete(
                    oldTasks,
                    eventSettings,
                    userProfileName,
                    eduOppLimitString
                );
            }
        }
    }

    /**
    * @description Logic to apply before inserting new Events
    * @author cdellac@penrodsoftware.com | 08-04-2021 
    * @param List<Event> events 
    **/
    public static void beforeInsert(List<Task> tasks, Map<String, String[]> eventSettings, String userProfileName, String eduOppLimitString) {

        Integer daysLimit = Integer.valueOf(eventSettings.get(eduOppLimitString + ' - Add')[0]);
        List<String> profileNamesSettings = eventSettings.get('Edu Opp Profile');
        List<String> cesProfileNames = eventSettings.get('CES Profile');
        Integer cesAdd = Integer.valueOf(eventSettings.get('CES - Add')[0]);
        Integer cesEdit = Integer.valueOf(eventSettings.get('CES - Edit')[0]);
        Integer cesDelete = Integer.valueOf(eventSettings.get('CES - Delete')[0]);
        
        List<String> prescriberProfileNames = eventSettings.get('Prescriber Activity Profile');
        Integer prescriberAdd = Integer.valueOf(eventSettings.get('Prescriber Activity - Add')[0]);
        Integer prescriberEdit = Integer.valueOf(eventSettings.get('Prescriber Activity - Edit')[0]);
        Integer prescriberDelete = Integer.valueOf(eventSettings.get('Prescriber Activity - Delete')[0]);
        
        for (Task task : tasks) {
            handleAddEduOppOnEvent(daysLimit, profileNamesSettings, task, userProfileName);

            evaluatePrescriberActivityScenario(task,prescriberProfileNames,userProfileName,prescriberAdd,prescriberEdit,prescriberDelete,true,false,false);
           	
            evaluateCesScenario(task,cesProfileNames,userProfileName,cesAdd,cesEdit,cesDelete,true,false,false);
        }
    }
    
    /**
    * @description Logic to apply before updating new Events
    * @author cdellac@penrodsoftware.com | 08-04-2021 
    * @param Map<Id Event> events 
    **/
    public static void beforeUpdate(List<Task> tasks, List<Task> oldTasks, Map<String, String[]> eventSettings, String userProfileName, String eduOppLimitString) {

        Map<Id,Task> oldTaskMap =  new Map<Id, Task>(oldTasks);
        List<String> settings = eventSettings.get('Event Lock Profile');
        Integer daysLimit = Integer.valueOf(eventSettings.get(eduOppLimitString + ' - Edit')[0]);
        List<String> profileNamesSettings = eventSettings.get('Edu Opp Profile');
        List<String> cesProfileNames = eventSettings.get('CES Profile');
        Integer cesAdd = Integer.valueOf(eventSettings.get('CES - Add')[0]);
        Integer cesEdit = Integer.valueOf(eventSettings.get('CES - Edit')[0]);
        Integer cesDelete = Integer.valueOf(eventSettings.get('CES - Delete')[0]); 
        
        List<String> prescriberProfileNames = eventSettings.get('Prescriber Activity Profile');
        Integer prescriberAdd = Integer.valueOf(eventSettings.get('Prescriber Activity - Add')[0]);
        Integer prescriberEdit = Integer.valueOf(eventSettings.get('Prescriber Activity - Edit')[0]);
        Integer prescriberDelete = Integer.valueOf(eventSettings.get('Prescriber Activity - Delete')[0]); 

        Map<String,List<String>> taskCreatedByUserProfile = getTaskRecordCreatedByProfile(tasks);

        for (Task task: tasks) {

            if(!isRunningUserAssignedManagerOrCreatedByUser(task)){
                task.addError(BLOCK_UPDATE_MESSAGE);
            }

            Task oldTask = oldTaskMap.get(task.Id);
            handleEventLockProfileOnEvent(settings, task, oldTask, userProfileName);
            handleUpdateEduOppOnEvent(daysLimit, profileNamesSettings, task, userProfileName);
            
            evaluatePrescriberActivityScenario(task,prescriberProfileNames,userProfileName,prescriberAdd,prescriberEdit,prescriberDelete,false,true,false);

            
            //CES Scenario
            for(String profileName : taskCreatedByUserProfile.keySet()){
                //this means we found the current task's created by profile
                if( taskCreatedByUserProfile.get(profileName).contains(task.createdById) ){
            		evaluateCesScenario(task,cesProfileNames,userProfileName,cesAdd,cesEdit,cesDelete,false,false,true);
                }
            }
        }
    }
    
    /**
    * @description Logic to apply before deleting Events
    * @author cdellac@penrodsoftware.com | 08-04-2021 
    * @param Map<Id Event> events 
    **/
    public static void beforeDelete(List<Task> tasks, Map<String, String[]> eventSettings, String userProfileName, String eduOppLimitString) {

        Integer daysLimit = Integer.valueOf(eventSettings.get(eduOppLimitString + ' - Delete')[0]);
        List<String> profileNamesSettings = eventSettings.get('Edu Opp Profile');
        
        List<String> cesProfileNames = eventSettings.get('CES Profile');
        Integer cesAdd = Integer.valueOf(eventSettings.get('CES - Add')[0]);
        Integer cesEdit = Integer.valueOf(eventSettings.get('CES - Edit')[0]);
        Integer cesDelete = Integer.valueOf(eventSettings.get('CES - Delete')[0]); 
        List<String> prescriberProfileNames = eventSettings.get('Prescriber Activity Profile');
        Integer prescriberAdd = Integer.valueOf(eventSettings.get('Prescriber Activity - Add')[0]);
        Integer prescriberEdit = Integer.valueOf(eventSettings.get('Prescriber Activity - Edit')[0]);
        Integer prescriberDelete = Integer.valueOf(eventSettings.get('Prescriber Activity - Delete')[0]); 

        Map<String,List<String>> taskCreatedByUserProfile = getTaskRecordCreatedByProfile(tasks);
        
        for (Task task: tasks) {
            if(!isRunningUserAssignedManagerOrCreatedByUser(task)){
                task.addError(BLOCK_DELETE_MESSAGE);
            }

            handleDeleteEduOppOnEvent(daysLimit, profileNamesSettings, task, userProfileName);
            
            evaluatePrescriberActivityScenario(task,prescriberProfileNames,userProfileName,prescriberAdd,prescriberEdit,prescriberDelete,false,false,true);
            
            //CES Scenario
            for(String profileName : taskCreatedByUserProfile.keySet()){
                //this means we found the current task's created by profile
                if( taskCreatedByUserProfile.get(profileName).contains(task.createdById) ){
            		evaluateCesScenario(task,cesProfileNames,userProfileName,cesAdd,cesEdit,cesDelete,false,false,true);
                }
            }
        }
    }

    // END OF TRIGGER DEFAULT FUNCTIONS -----------------------------------------------

    // LOGIC PROCESSOR FUNCTIONS -----------------------------------------------

	public static void evaluateCesScenario(Task task, List<String> cesProfileNames, String userProfileName,Integer cesAdd,Integer cesEdit,Integer cesDelete,Boolean isInsert,Boolean isUpdate,Boolean isDelete){
        
        for(String cesProfileName : cesProfileNames){
            //this means we've got a match with profiles within the CES scenario
            if(cesProfileName == userProfileName){
                //now run the CES scenario checks
                Integer tempRestrictionCheck = cesAdd;
               	Date compareAgainstDate = task.Completed_Date__c;
                String errorMessage = BEFORE_INSERT_ERROR_MESSAGE;
                
                if(isUpdate){
                    tempRestrictionCheck = cesEdit;
                    compareAgainstDate = task.ActivityDate;
                    errorMessage = BEFORE_UPDATE_ERROR_MESSAGE;
                }
                
                if(isDelete){
                    tempRestrictionCheck = cesDelete;
                    compareAgainstDate = task.ActivityDate;
                    errorMessage = BEFORE_DELETE_ERROR_MESSAGE;
                }
                
                if (compareAgainstDate != null) {
                    Integer tempDateCompare = compareAgainstDate.daysBetween(today);
                    if( tempDateCompare >= tempRestrictionCheck){
                        task.addError(
                            errorMessage
                        );
                    }
                }
              
            }
        }
    }
    
	public static void evaluatePrescriberActivityScenario(Task task, List<String> prescriberProfileNames, String userProfileName,Integer prescriberAdd,Integer prescriberEdit,Integer prescriberDelete,Boolean isInsert,Boolean isUpdate,Boolean isDelete){
        if(PRESCRIBER_TYPE.contains(task.Type__c)){
            for(String prescriberProfileName : prescriberProfileNames){
                //this means we've got a match with profiles within the CES scenario
                if(prescriberProfileName == userProfileName){
                    //now run the prescriber activity scenario checks
                    Integer tempRestrictionCheck = prescriberAdd;
                    Date compareAgainstDate;
                    
                    if(task.ActivityDate == null){
                        compareAgainstDate = task.Completed_Date__c;
                    }else{
                        compareAgainstDate = task.ActivityDate;
                    }
                    
                    String errorMessage = BEFORE_INSERT_ERROR_MESSAGE;

                    if(isUpdate){
                        tempRestrictionCheck = prescriberEdit;
                        errorMessage = BEFORE_UPDATE_ERROR_MESSAGE;
                    }
                    
                    if(isDelete){
                        tempRestrictionCheck = prescriberDelete;
                        errorMessage = BEFORE_DELETE_ERROR_MESSAGE;
                    }
                    
                    Integer tempDateCompare = compareAgainstDate.daysBetween(today);
                    
                    if( tempDateCompare >= tempRestrictionCheck){
                        task.addError(
                            errorMessage
                        );
                    }
                }
            }
        }
    }

    
    private static Map<String,List<String>> getTaskRecordCreatedByProfile(List<Task> tasks){
        Map<String,List<String>> result = new Map<String,List<String>>();
        Set<String> createdByIds = new Set<String>();

        try{
            for(Task task : tasks){
                createdByIds.add(task.createdById);
            }
            

            if(createdByIds.size() > 0){
                List<User> users = [
                    SELECT Id,Profile.Name
                      FROM User
                     WHERE Id IN :createdByIds
                ];
                

                for(User usr : users){
                    List<String> tempList = new List<String>();
                    if(result.containsKey(usr.Profile.Name)){
                        tempList = result.get(usr.Profile.Name);
                    }

                    tempList.add(usr.Id);

                    result.put(usr.Profile.Name,tempList);
                }
            }

        }
        catch(Exception e){
            System.debug('There was an unexpected error in TaskTriggerHandler.getTaskRecordCreatedByProfile - '+e.getMessage() + '; ' +e.getLineNumber());
        }

        return result;
    }


    /**
    * @description Handle the Event Setting "Event Lock Profile"
    * @author cdellac@penrodsoftware.com | 08-04-2021 
    * @param List<String> profileNames 
    * @param Event Event 
    * @param String userProfileName 
    **/
    private static void handleEventLockProfileOnEvent(List<String> profileNames, Task task,Task oldTask, String userProfileName) {
        // Prevent pending events to be edited by users of profile SSR
        for (String profileName: profileNames) {
            //  If the user profile is part of the Setting's list of profile, prevent from editing the Event
            if (oldTask.Approval_Status__c == 'Pending' && userProfileName == profileName) {
                task.addError(ERROR_MESSAGE);
                return;
            }
        }
    }


    /**
   * @description Prevents new events from being created if the start date is > than "daysLimit" days ago
    * @author cdellac@penrodsoftware.com | 08-04-2021 
    * @param Integer daysLimit 
    * @param List<String> profileNames 
    * @param Event event 
    * @param String userProfileName 
    **/
    private static void handleAddEduOppOnEvent(Integer daysLimit, List<String> profileNames, Task task, String userProfileName) {
		
        if(task.Type__c == EDUCATIONAL_TYPE){
            for (String profileName: profileNames) {
                //  If the user profile is part of the Setting's list of profile, prevent from editing the Event
                if (task.ActivityDate != null) {
                    // You can only create new Events of type Educational Opportunity within 4 days of the Start date time
                    Integer diffDays = Date.valueOf(task.ActivityDate).daysBetween(today);    
                    if (diffDays > daysLimit) {
                        task.addError(BEFORE_INSERT_ERROR_MESSAGE);
                        return;
                    }
                }
            }
        }
   }
   
   /**
   * @description Prevents events from being updated if the start date is > than "daysLimit" days ago
   * @author cdellac@penrodsoftware.com | 08-04-2021 
   * @param Integer daysLimit 
   * @param List<String> profileNames 
   * @param Event event 
   * @param String userProfileName 
   **/
   private static void handleUpdateEduOppOnEvent(Integer daysLimit, List<String> profileNames, Task task, String userProfileName) {
		if(task.Type__c == EDUCATIONAL_TYPE){
            for (String profileName: profileNames) {
                //  If the user profile is part of the Setting's list of profile, prevent from editing the Event
                //  temp replaced activity date for end date. 
                if (task.ActivityDate != null) {
                    // You can only create new Events of type Educational Opportunity within 4 days of the Start date time
                    Integer diffDays = Date.valueOf(task.ActivityDate).daysBetween(today);    
                    if (diffDays > daysLimit) {
                        task.addError(BEFORE_UPDATE_ERROR_MESSAGE);
                        return;
                    }
                }
            }
        }
    }

    /**
    * @description Prevents events from being deleted if the start date is > than "daysLimit" days ago
    * @author cdellac@penrodsoftware.com | 08-04-2021 
    * @param Integer daysLimit 
    * @param List<String> profileNames 
    * @param Event event 
    * @param String userProfileName 
    **/
    private static void handleDeleteEduOppOnEvent(Integer daysLimit, List<String> profileNames, Task task, String userProfileName) {
        if(task.Type__c == EDUCATIONAL_TYPE){

            for (String profileName: profileNames) {
                //  If the user profile is part of the Setting's list of profile, prevent from editing the Event
                //  //  temp replaced activity date for end date.
                if (task.ActivityDate != null) {
                    // You can only create new Events of type Educational Opportunity within 4 days of the Start date time
                    Integer diffDays = Date.valueOf(task.ActivityDate).daysBetween(today);    
                    
                    if (diffDays > daysLimit) {
                        task.addError(BEFORE_DELETE_ERROR_MESSAGE);
                        return;
                    }
                }
            }
        }
    }

    // END OF LOGIC PROCESSOR FUNCTIONS -----------------------------------------------

    // HELPER/FETCHING FUNCTIONS -----------------------------------------------

    /**
    * @description Retrives the Event Settings from the custom metadata and builds a map 
    * @author cdellac@penrodsoftware.com | 08-04-2021 
    * @return Map<String, List<String>> , where the key is a setting name, and Values are the settings' values
    **/
    @TestVisible private static Map<String,List<String>> getEventSettings() {

        Map<String, List<String>> eventSettingsMap = new Map<String, List<String>>();
        List<Event_Setting__mdt> settings = [SELECT Id,
                                                Label, 
                                                Value__c
                                            FROM Event_Setting__mdt];

        for (Event_Setting__mdt setting : settings) {
            
            List<String> settingList = eventSettingsMap.get(setting.Label);
            if (settingList == null) {
                eventSettingsMap.put(setting.Label, new List<String> { setting.Value__c });
            }
            else {
                settingList.add(setting.Value__c);
                eventSettingsMap.put(setting.Label, settingList);
            }
        }
        return eventSettingsMap;
    }

    /**
    * @description Returns the connected user's profile Name
    * @author cdellac@penrodsoftware.com | 08-04-2021 
    * @return String 
    **/
    private static String getUserProfileName() {
        return [SELECT Name
                FROM Profile
                WHERE Id = :UserInfo.getProfileId()].Name;
    }

    private static Boolean isRunningUserAssignedManagerOrCreatedByUser(Task t) {
        return ((UserInfo.getUserId() == t?.OwnerId)||
            (UserInfo.getUserId() == t?.My_Manager__c)||
            (UserInfo.getUserId() == t?.CreatedById));
    }
       
    // END OF HELPER/FETCHING FUNCTIONS -----------------------------------------------

}
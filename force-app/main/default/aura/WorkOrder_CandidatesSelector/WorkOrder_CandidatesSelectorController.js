({
    doInit : function(component, event, helper) {
        component.set("v.columns", [
            {label: 'Name', fieldName: 'ResourceLink', type: 'url', wrapText: true,typeAttributes: {
                label: { 
                    fieldName: 'Name'
                },
                target : '_self'
            }},
            {label: 'Grade', fieldName: 'Grade', type: 'Integer', initialWidth: 80}, 
            {label: 'Email', fieldName: 'Email', type: 'email'},
            {label: 'Phone Number', fieldName: 'PhoneNumber', type: 'phone', initialWidth: 130},
            {label: 'Service Territory', fieldName: 'PrimaryServiceTerritoryName', type: 'String', wrapText: true,  initialWidth: 150},
            /*  {label: 'Earliest Start', fieldName: 'Start', type: 'date',  typeAttributes: {
                weekday: 'short',
                year: 'numeric',
                month: 'short',
                day: 'numeric',
                hour: '2-digit',
                minute: '2-digit', 
                timeZone:'UTC'
                }
            }, */
            {label: 'Primary Language', fieldName: 'PrimaryLanguage', type: 'String', wrapText: true},
            {label: 'Secondary Languages', fieldName: 'SecondaryLanguages', type: 'String', wrapText: true},
            {label: 'Distance (miles)', fieldName: 'Distance', type: 'Decimal', initialWidth: 150},
            {label: 'Weekly Activity Count', fieldName: 'WeeklyActivityCount', type: 'Decimal'},
            {label: 'Has Monitor', fieldName: 'HasMonitor', type: 'String'},
            {label: 'Age of Oldest Monitor', fieldName: 'AgeOfOldestMonitor', type: 'Decimal'},
            
            // {label: 'Monthly Fitting Count', fieldName: 'MonthlyFittingCount', type: 'Integer'}
        ]);
        helper.getSchedulingPoliciesName(component);
        helper.loadAllCandidates(component);
    },
    
    loadAllCandidates : function(component, event, helper) {
        helper.loadAllCandidates(component);
    },
    
    openServiceResource : function (component, event, helper) {
        var ServiceResourceId = event.target.id;
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": ServiceResourceId,
            "slideDevName": "related"
        });
        navEvt.fire();
    },
    
    // this function automatic call by aura:waiting event  
    showSpinner: function(component, event, helper) {
        // make Spinner attribute true for display loading spinner 
        component.set("v.Spinner", true); 
    },
    
    // this function automatic call by aura:doneWaiting event 
    hideSpinner : function(component,event,helper){
        // make Spinner attribute to false for hide loading spinner    
        component.set("v.Spinner", false);
    },
    
    getSelectedResourceIds : function(component,event,helper){
        component.set("v.ResourcesSelected", false);
        component.set("v.SingleResourcesSelected", false);  
        var selRows = event.getParam('selectedRows');
        var selectedRowsIds = [];
        for(var i=0;i<selRows.length;i++){
            selectedRowsIds.push(selRows[i].ResourceId);  
            component.set("v.ResourcesSelected", true);
        } 
        if(selectedRowsIds.length==1)
        {
            component.set("v.SingleResourcesSelected", true);  
        }
        component.set("v.SelectedResourceIds", selectedRowsIds);
    },
    
    refreshResourcesList : function(component,event,helper){
        component.set("v.Spinner", true); 
        helper.loadAllCandidates(component);
    },

    handleNextButtonClick : function(component,event,helper){
        
        var action="NEXT";
        
        var navigate = component.get('v.navigateFlow');  
        navigate(action); 
        
    } ,
    handleScheduleButtonClick : function(component,event,helper){
        
        var flow = component.find("myFlow");
        var inputVariables = [
            {
                name : 'SAID',
                type : 'String',
                value : component.get("v.ServiceAppointmentId")
            },
            {
                name : 'SRID',
                type : 'String',
                value : component.get("v.SelectedResourceIds")
            }
            ];
        
        flow.startFlow("Schedule_Service_Appointment_from_Get_Candidates",inputVariables); 
   
        
    } 
    
})
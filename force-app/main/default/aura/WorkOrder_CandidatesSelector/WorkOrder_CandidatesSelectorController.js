({
	doInit : function(component, event, helper) {
        component.set("v.columns", [
            {label: 'Name', fieldName: 'Name', type: 'String', wrapText: true},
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
            {label: 'Weekly Activity Count', fieldName: 'WeeklyActivityCount', type: 'Integer'},
            {label: 'Monthly Fitting Count', fieldName: 'MonthlyFittingCount', type: 'Integer'}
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
    
    removeCandidateFromSelection : function (component, event, helper) {
        var ServiceResourceId = event.getSource().get("v.value");
        
        helper.removeFromSelection(component, helper, ServiceResourceId);
        helper.removeSelectedCandidate(component, helper, ServiceResourceId);
    },
    
    AddCandidateToSelection : function (component, event, helper) {
        var ServiceResourceId = event.getSource().get("v.value");
        
        helper.AddToSelection(component, helper, ServiceResourceId);
        helper.addSelectedCandidate(component, helper, ServiceResourceId);
    },
    
 ValidateCandidateToSelection : function (component, event, helper) {
        var SelectedList = component.get("v.CandidatesSelected");
        
        if (SelectedList.length > 1)
            window.alert($A.get("$Label.c.CandidatesSelector_MaxmimumCandidate"));
        else if (SelectedList.length < 1)
            window.alert($A.get("$Label.c.CandidatesSelector_MinimumCandidate"));
            else
                helper.ValidateCandidateToSelection(component);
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
    }
    
    
})
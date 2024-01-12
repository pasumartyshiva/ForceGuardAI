({
	
    getSchedulingPoliciesName : function(component, helper) {
        var action = component.get("c.getSchedulingPoliciesName");
        
        action.setCallback(this, function(a) {
            if (a.getState() === "SUCCESS") {
                component.set("v.SchedulingPolicyNames", a.getReturnValue());
            } else if (a.getState() === "ERROR") {
                $A.log("Errors", a.getError());
            }
        });
        $A.enqueueAction(action);
    },
    
    loadAllCandidates : function(component, helper) {
        var action = component.get("c.getCandidates");
        
        action.setParams({
            "ServicePolicyName":component.get("v.SchedulingPolicyName"),
            "ObjectId":component.get("v.ServiceAppointmentId"),
            "SObjectName":component.get("v.sObjectName")
        });
        
        action.setCallback(this, function(a) {
            if (a.getState() === "SUCCESS") {
                var results = a.getReturnValue();
				if (results != null)
                	results.sort(function(a,b) {return (a.Grade > b.Grade) ? -1 : ((b.Grade > a.Grade) ? 1 : 0);} );
                var newSelectedList =[];
                var newListedList =[];
                console.log('results'+JSON.stringify(results));
                for(var i in results) {
                    if (results[i].Checked)
            			newSelectedList.push(results[i]);
                    else
                        newListedList.push(results[i]);
        		}
                console.log('newSelectedList'+JSON.stringify(newSelectedList));
                console.log('newListedList'+JSON.stringify(newListedList));
                component.set("v.CandidatesSelected", newSelectedList);
    			component.set("v.CandidatesListed", newListedList);
                component.set("v.Spinner", false);
            } else if (a.getState() === "ERROR") {
                $A.log("Errors", a.getError());
                component.set("v.Spinner", false);
            }
        });
        $A.enqueueAction(action);
    },
    
    ValidateCandidateToSelection : function(component, helper) {
        var action = component.get("c.dispatch");
        
        action.setParams({
            "ObjectId" : component.get("v.ServiceAppointmentId"),
            "SObjectName" : component.get("v.sObjectName"),
            "ServicePolicyName":component.get("v.SchedulingPolicyName")
        });
        action.setCallback(this, function(a) {
            if (a.getState() === "SUCCESS") {
                var results = a.getReturnValue();
                swal({
                    title: 'Assignment successfully confirmed',
                    text: '',
                    type: 'success'
                	},
                     function(){
                     });
            } else if (a.getState() === "ERROR") {
                $A.log("Errors", a.getError());
            }
        });
        $A.enqueueAction(action);
    },
    
    removeSelectedCandidate : function(component, helper, ServiceResourceId) {
        var action = component.get("c.removeCandidate");
        
        action.setParams({
            "ObjectId":component.get("v.ServiceAppointmentId"),
            "SObjectName":component.get("v.sObjectName"),
            "ServiceResourceId":ServiceResourceId
        });
        
        action.setCallback(this, function(a) {
            if (a.getState() === "SUCCESS") {
            } else if (a.getState() === "ERROR") {
                $A.log("Errors", a.getError());
            }
        });
        $A.enqueueAction(action);
    },
    
    removeFromSelection : function(component, helper, SelectionId) {
        var SelectedList = component.get("v.CandidatesSelected");
        var newSelectedList =[];
        var ListedList = component.get("v.CandidatesListed");
        var newListedList =[];
        
        for(var i in ListedList) {
            newListedList.push(ListedList[i]);
        }
        for(var i in SelectedList) {
            if (SelectedList[i].ServiceResource.Id == SelectionId)
            	newListedList.push(SelectedList[i]);
            else
                newSelectedList.push(SelectedList[i]);
        }
        newSelectedList.sort(function(a,b) {return (a.Grade > b.Grade) ? -1 : ((b.Grade > a.Grade) ? 1 : 0);} );
        newListedList.sort(function(a,b) {return (a.Grade > b.Grade) ? -1 : ((b.Grade > a.Grade) ? 1 : 0);} );
        component.set("v.CandidatesSelected", newSelectedList);
    	component.set("v.CandidatesListed", newListedList);
    },
    
    addSelectedCandidate : function(component, helper, ServiceResourceId) {
        var action = component.get("c.addCandidate");
        
        action.setParams({
            "ObjectId":component.get("v.ServiceAppointmentId"),
            "SObjectName":component.get("v.sObjectName"),
            "ServiceResourceId":ServiceResourceId,
            "ServicePolicyName":component.get("v.SchedulingPolicyName"),
        });
        
        action.setCallback(this, function(a) {
            if (a.getState() === "SUCCESS") {
            } else if (a.getState() === "ERROR") {
                $A.log("Errors", a.getError());
            }
        });
        $A.enqueueAction(action);
    },
    
    AddToSelection : function(component, helper, SelectionId) {
        var SelectedList = component.get("v.CandidatesSelected");
        var newSelectedList =[];
        var ListedList = component.get("v.CandidatesListed");
        var newListedList =[];
        
        for(var i in SelectedList) {
            newSelectedList.push(SelectedList[i]);
        }
        for(var i in ListedList) {
            if (ListedList[i].ServiceResource.Id == SelectionId) {
            	newSelectedList.push(ListedList[i]);
                
            } else
                newListedList.push(ListedList[i]);
        }
        newSelectedList.sort(function(a,b) {return (a.Grade > b.Grade) ? -1 : ((b.Grade > a.Grade) ? 1 : 0);} );
        newListedList.sort(function(a,b) {return (a.Grade > b.Grade) ? -1 : ((b.Grade > a.Grade) ? 1 : 0);} );
        component.set("v.CandidatesSelected", newSelectedList);
    	component.set("v.CandidatesListed", newListedList);
    }
})
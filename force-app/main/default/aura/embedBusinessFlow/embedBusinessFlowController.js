({
    init : function (component) {
        // Find the component whose aura:id is "flowData"
        component.set('v.isOpen', true);
        var flow = component.find("flowData");
        flow.startFlow("Business_Plans");
    },
    closeFlowModal : function(component, event, helper) {
        component.set("v.isOpen", false);
    },
    closeModalOnFinish : function(component, event, helper) {
        if(event.getParam('status') === "FINISHED") {
            component.set("v.isOpen", false);
        }
    }
})
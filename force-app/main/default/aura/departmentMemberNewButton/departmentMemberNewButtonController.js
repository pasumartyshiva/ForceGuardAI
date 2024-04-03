({
    doInit: function (component, event, helper) {
        component.set("v.recordId", helper.getRecordIdFromPageReference(component));
    },

    handleRender: function (component, event, helper) {
        let recordId = component.get("v.recordId");
        if (recordId !== helper.getRecordIdFromPageReference(component)) {
            $A.get('e.force:refreshView').fire();
        }
    },

    handleEvent: function (component, event) {
        console.log('here');
    }
})
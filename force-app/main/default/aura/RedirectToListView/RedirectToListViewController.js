({
    invoke : function(component, event, helper) {
        window.location.href = "/lightning/o/" + component.get("v.ObjectAPI") + "/list?filterName=" + component.get("v.FilterId");
    }
})
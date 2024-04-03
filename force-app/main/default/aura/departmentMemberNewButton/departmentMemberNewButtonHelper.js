({
    getRecordIdFromPageReference: function(component) {
        let pageRef = component.get("v.pageReference");
        console.log('Page Ref is ' + JSON.stringify(pageRef));
        let state = pageRef.state; // state holds any query params
        let base64Context = state.inContextOfRef;
        if (base64Context.startsWith("1.")) {
            base64Context = base64Context.substring(2);
        }
        let addressableContext = JSON.parse(window.atob(base64Context));
        return addressableContext.attributes.recordId;
    }
});
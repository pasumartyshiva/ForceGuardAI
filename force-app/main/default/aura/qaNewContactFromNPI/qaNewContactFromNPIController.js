({
  closeAction: function (component, event, helper) {
    window.history.back();
  },

  init: function (component) {
    // let pageRef = component.get('v.pageReference');
    // if (!pageRef) return;
    //   let state = pageRef.state; // state holds any query params
    //   let base64Context = state.inContextOfRef;
    //
    //   For some reason, the string starts with '1.', if somebody knows why,
    //   this solution could be better generalized.
      // if (base64Context.startsWith("1.")) {
      //   base64Context = base64Context.substring(2);
      // }
      // let addressableContext = JSON.parse(window.atob(base64Context));
      // if (
      //     addressableContext.attributes.recordId &&
      //     addressableContext.attributes.recordId.startsWith("001")
      // ) {
      //   component.set("v.accountId", addressableContext.attributes.recordId);
      // }
    }

});
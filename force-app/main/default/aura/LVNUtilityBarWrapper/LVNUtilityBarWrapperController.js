({
    init : function(component, event, helper) {
        setTimeout(() => {
            var utilityAPI = component.find("UtilityBarEx");
            utilityAPI.setPanelHeight({heightPX :window.innerHeight - 40});
            utilityAPI.setPanelWidth({widthPX :340});
            utilityAPI.isUtilityPoppedOut().then(function(response) {
                if(response) {
                    utilityAPI.setPanelHeight({heightPX :screen.height});
                    utilityAPI.setPanelWidth({widthPX :screen.width});
                }
            })
            .catch(function(error) {
                console.log(error);
            });
        }, 100);
    }
})
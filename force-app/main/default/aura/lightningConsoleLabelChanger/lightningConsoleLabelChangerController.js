({
    doInit: function (cmp) {
        let fieldFromRecord = cmp.get("v.fieldName");
        if (fieldFromRecord) {
            var workspaceAPI = cmp.find("workspace");
            workspaceAPI.getAllTabInfo()
            .then(function (response) {
                for(let i=0; i<response.length; i++){                   
                    let responseSubTab = response[i].subtabs;

                    for(let j=0; j<responseSubTab.length; j++){
                        if(responseSubTab[j].pageReference.attributes.objectApiName == 'Case' && responseSubTab[j].customTitle == undefined){
                            console.log('**Sub tab**');
                            cmp.set("v.currentTabId", responseSubTab[j].tabId);
                            cmp.find("getCaseRecord").set("v.recordId", responseSubTab[j].pageReference.attributes.recordId);
                            cmp.find("getCaseRecord").reloadRecord();
                        }
                    }
                    if(response[i].pageReference.attributes.objectApiName == 'Case' && response[i].customTitle == undefined){
                        console.log('**Parent Tab**');
                        cmp.set("v.currentTabId", response[i].tabId);
                        cmp.find("getCaseRecord").set("v.recordId", response[i].pageReference.attributes.recordId);
                        cmp.find("getCaseRecord").reloadRecord();
                    }
                }
            })
            .catch(function (error) {
                console.log(error);
            });
        }        
    },
    
    handleRecordUpdated: function (cmp) {
        var workspaceAPI = cmp.find("workspace");
        console.log('Case Record ** '+JSON.stringify(cmp.get("v.CaseRecord")));
        if(cmp.get("v.CaseRecord.RecordType.Name") == 'Order'){
            workspaceAPI.setTabLabel({
                tabId: cmp.get("v.currentTabId"),
                label: cmp.get("v.CaseRecord.Order_Id__c") + " | Order"
            });
        }
    }
});
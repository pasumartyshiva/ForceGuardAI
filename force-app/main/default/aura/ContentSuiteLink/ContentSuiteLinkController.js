({
    doInit : function(component, event, helper) {
        var pageReference = component.get("v.pageReference");
        
        if (pageReference && pageReference.state) {
            // Access values from PageReference state
            var recordId = pageReference.state.c__recordId;
            var fileExtension= pageReference.state.c__extension;
            var fileId= pageReference.state.c__ContentSuiteId;
            var fileName = pageReference.state.c__Name;
            
        }
        
        var workspaceAPI = component.find("workspace");
        workspaceAPI.getEnclosingTabId().then(function(tabId) {
            
            component.set("v.DocumentTabId",tabId);
        })
        .catch(function(error) {
            console.log(error);
        });
        
        // Use the record ID as needed (e.g., fetch additional data)
        console.log('Record ID:', recordId);
        
            helper.fetchBlobFile(component, fileId)
            .then($A.getCallback(function(blobWrapper){
                // Decode the Base64 data to Blob
                console.log('==blobWrapper==',blobWrapper);
                console.log('==fileName==',fileName);
                console.log('==fileExtension==',fileExtension);
                helper.base64toBlob(blobWrapper.blobDataBase64, blobWrapper.contentType, fileExtension )
                .then($A.getCallback(function(blobi){
                    console.log('==blobData==',blobi);
                    helper.displayBlobInNewTab(component,event,helper,blobi, fileName, fileExtension); 
                    console.log('Server response:', result);
                    
                }))
                .catch($A.getCallback(function(){
                    //catch errors
                }));
            }))
            .catch($A.getCallback(function(){
                //catch errors
            }));
            console.log('==blobData==',blobData);
            // Display the blob in a new browser tab
            console.log('Server response:', result);
		
        
    }
    
    
})
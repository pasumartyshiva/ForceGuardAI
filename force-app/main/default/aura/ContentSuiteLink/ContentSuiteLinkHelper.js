({
    closeSubtab: function (cmp, event, helper) {
       
        var workspaceAPI = cmp.find("workspace");
        var TabId = cmp.get("v.DocumentTabId");
        console.log('==tabid==',TabId);
        workspaceAPI.closeTab({tabId: TabId});
        workspaceAPI.getTabInfo().then(function(response) {
            var focusedTabId = response.parentTabId ;
            workspaceAPI.closeTab({tabId: focusedTabId});
        })
        .catch(function(error) {
            console.log(error);
        });
    },
    
    fetchBlobFile : function(component, fileName){
        return new Promise($A.getCallback(function(resolve, reject) {
            var action = component.get("c.apiCallToGetPDF");
            console.log('inside other helper:', fileName);
            action.setParams({
                docId: fileName
            });
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    // Set the blob data attribute
                    console.log('==response==',response.getReturnValue());
                    var blobWrapper = response.getReturnValue();
                    
                    resolve(blobWrapper);
                    
                    
                } else {
                    console.error("Error fetching blob data");
                }
            });
            
            $A.enqueueAction(action);
        }));
    },
    
    displayBlobInNewTab : function(cmp, event, helper, blob, fileName, fileExtension) {
        // Create a Blob URL
        console.log('==blob==',blob);
        var workspaceAPI = cmp.find("workspace");
        var TabId = cmp.get("v.DocumentTabId");
        if(fileExtension == 'docx'){
            var blobUrl = URL.createObjectURL(blob);
            console.log('==blobUrl==',blobUrl);
            // Open a new browser tab with the Blob URL
            var downloadLink = document.createElement('a');
            downloadLink.href = blobUrl;
            downloadLink.download = fileName; 
            
            // Append the <a> element to the body and trigger a click
            document.body.appendChild(downloadLink);
            downloadLink.click();
            
            // Remove the <a> element
            document.body.removeChild(downloadLink);
            
            console.log('==tabid==',TabId);
            //workspaceAPI.closeTab({tabId: TabId});
            workspaceAPI.getTabInfo().then(function(response) {
                var focusedTabId = response.parentTabId ;
                workspaceAPI.closeTab({tabId: TabId});
            })
            .catch(function(error) {
                console.log(error);
            });
        }else if(fileExtension == 'pdf'){
            
            var blobUrl = URL.createObjectURL(blob);
            console.log('==blobUrl==',blobUrl);
            // Open a new browser tab with the Blob URL
            var downloadLink = document.createElement('a');
            downloadLink.href = blobUrl;
            document.body.appendChild(downloadLink);
            downloadLink.click();
            
            // Remove the <a> element
            document.body.removeChild(downloadLink); 
            
            document.body.removeChild(downloadLink);
            workspaceAPI.getTabInfo().then(function(response) {
                var focusedTabId = response.parentTabId ;
                workspaceAPI.closeTab({tabId: focusedTabId});
            })
            .catch(function(error) {
                console.log(error);
            });
            
        }else if(fileExtension == 'png' || fileExtension == 'jpg'){
           
            var blobUrl = URL.createObjectURL(blob);
            console.log('==blobUrl==',blobUrl);
            // Open a new browser tab with the Blob URL
            var downloadLink = document.createElement('a');
            downloadLink.href = blobUrl;
            downloadLink.download = fileName; // You can set the desired file name
            
            // Append the <a> element to the body and trigger a click
            document.body.appendChild(downloadLink);
            downloadLink.click();
            
            // Remove the <a> element
            document.body.removeChild(downloadLink);
            workspaceAPI.getTabInfo().then(function(response) {
                var focusedTabId = response.parentTabId ;
                workspaceAPI.closeTab({tabId: TabId});
            })
            .catch(function(error) {
                console.log(error);
            });
            
        } else{
            var blobUrl = URL.createObjectURL(blob);
            console.log('==blobUrl==',blobUrl);
            console.log('==here finally==',fileExtension, fileName);
            // Open a new browser tab with the Blob URL
            var downloadLink = document.createElement('a');
            downloadLink.href = blobUrl;
            downloadLink.download = fileName; // You can set the desired file name
            
            // Append the <a> element to the body and trigger a click
            document.body.appendChild(downloadLink);
            downloadLink.click();
            
            // Remove the <a> element
            document.body.removeChild(downloadLink);
            
            console.log('==tabid==',TabId);
            
            workspaceAPI.getTabInfo().then(function(response) {
                var focusedTabId = response.parentTabId ;
                workspaceAPI.closeTab({tabId: TabId});
            })
            .catch(function(error) {
                console.log(error);
            });
        }
        
    },
    
    base64toBlob : function(base64Data, contentType, extension) {
        
        return new Promise($A.getCallback(function(resolve, reject) {
            var binaryString = window.atob(base64Data);
            var len = binaryString.length;
            var bytes = new Uint8Array(len);
            for (var i = 0; i < len; i++) {
                bytes[i] = binaryString.charCodeAt(i);
            }
            var singlequottedCT = '\''+ contentType + '\'';
            var blobi;
            console.log('=singlequottedCT=',singlequottedCT);
            console.log('=extension=',extension);
            if(extension == 'docx'){
                blobi = new Blob([bytes],{ type: 'application/octet-stream' });
            }else if(extension == 'pdf'){
                blobi = new Blob([bytes],{ type: 'application/pdf' });
            }else if(extension == 'png' ){
                blobi = new Blob([bytes],{ type: 'image/png' });
            }else if(extension == 'jpg'){
                blobi = new Blob([bytes],{ type: 'image/jpg' });
            }else if(extension == 'json'){
                blobi = new Blob([bytes],{ type: 'application/json' });
            }else{
                blobi = new Blob([bytes],{ type: 'application/octet-stream' });
            }
            if(blobi!=null){
                resolve(blobi);console.log('==blobi==',blobi);
                return blobi;
            }
        }));
        
    }
})
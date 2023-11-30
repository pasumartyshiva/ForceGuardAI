public class contentSuiteDocumentController {
    
    public static String pdfBase64 { get; private set; }
    
    @AuraEnabled(cacheable=true)
    public static BlobWrapper apiCallToGetPDF(String docId){
        
        system.debug('==docId='+docId);
        
        Http http2 = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:ZOLLContentSuite?csID='+docId); 
        req.setHeader('Accept', 'application/xml');
        req.setMethod('GET'); 
        req.SetTimeOut(20000);
        HttpResponse response = http2.send(req);
        
        if (response.getStatusCode() == 200) {
            
            System.debug('res' + response.getBody());
            System.debug('respp' + response.getbodyasBlob());
            System.debug('res ' + response.getHeader('Content-Type'));
            
            Blob someFile = response.getbodyasBlob();
            pdfBase64 = EncodingUtil.base64Encode(response.getBodyAsBlob());
            
            BlobWrapper result = new BlobWrapper(pdfBase64, response.getHeader('Content-Type'));
            
            return result;
        }
        else{
            return NULL;
        }
    }
    
    public class BlobWrapper {
        @AuraEnabled
        public STring blobDataBase64 { get; set; }
        @AuraEnabled
        public String contentType { get; set; }
        
        public BlobWrapper(String blobDataBase64, String contentType) {
            this.blobDataBase64 = blobDataBase64;
            this.contentType = contentType;
        }
    }
    
    
}
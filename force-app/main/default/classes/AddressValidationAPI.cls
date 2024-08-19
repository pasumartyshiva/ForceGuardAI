public class AddressValidationAPI {
    
    
    @AuraEnabled(cacheable=true)
    public static void apiCallToGetData(){
        
     
        String requestBodyJson = AddressValidationAPI.createSampleAddress();

        Http http2 = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:AddressValidation'); 
        req.setHeader('Content-Type', 'application/json');
        req.setBody(requestBodyJson);
        req.setMethod('POST'); 
        req.SetTimeOut(20000);
        HttpResponse response = http2.send(req);
        system.debug('=response='+response);
         System.debug('res' + response.getBody());
    }
    
    public static String createSampleAddress() {
        Map<String, Object> addressMap = new Map<String, Object>();
        // Exact Match = false;
         /*
        addressMap = new Map<String, Object>{
        'streetLine1' => '123 Main St',
        'streetLine2' => 'Apt 101',
        'city' => 'Springfield',
        'stateCode' => 'IL',
        'zipCode' => 62701,
        'country' => 'USA'
    };*/
        //Exact match = true
      addressMap = new Map<String, Object>{
        'streetLine1' => '121 Gamma Dr',
        'streetLine2' => '',
        'city' => 'Pittsburgh',
        'stateCode' => 'PA',
        'zipCode' => 15238,
        'country' => 'USA'
    };

    String serializedAddress = JSON.serialize(addressMap);
    System.debug(serializedAddress);
        return serializedAddress;
    }
        
    




}
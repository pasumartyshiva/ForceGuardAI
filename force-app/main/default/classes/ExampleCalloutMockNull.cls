@isTest
    global class ExampleCalloutMockNull implements HttpCalloutMock{
      global HttpResponse respond(HTTPRequest req){
        HttpResponse res = new HttpResponse();
        res.setStatus(null);
        res.setStatusCode(200);
        res.setBody(null);
        return null;
      }
    }
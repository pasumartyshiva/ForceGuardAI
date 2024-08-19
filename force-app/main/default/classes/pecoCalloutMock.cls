@isTest
    global class pecoCalloutMock implements HttpCalloutMock{
      global HttpResponse respond(HTTPRequest req){
        HttpResponse res = new HttpResponse();
        res.setStatus('OK');
        res.setStatusCode(200);
        res.setBody('[{"PECOS_ASCT_CNTL_ID":"0547569048"},{"PECOS_ASCT_CNTL_ID":"0547569048"}]');
        return res;
      }
    }
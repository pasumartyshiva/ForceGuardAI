@IsTest
private class CT_ProxyControllerTest {

    private static final String testClassName = 'CT_ProxyControllerTest.GetTestClass';

    @IsTest
    static void testFormResponse() {
        Map<String, Object> defaultResponse = CT_ProxyController.getDefaultResponse();
        Assert.isNotNull(defaultResponse);

        CT_Response testResponse = CT_ProxyController.formResponse(defaultResponse);
        Assert.isFalse(testResponse.isSuccess);
    }

    @IsTest
    static void testPerformRequest() {
        CT_Request request = new CT_Request();
        request.actionName = testClassName;
        request.requestData = new Map<String, Object>();
        CT_Response response = CT_ProxyController.performRequest(request);

        Assert.isTrue(response.isSuccess);
        Assert.areEqual((String) response.result, 'success');
    }

    @IsTest
    static void testPerformRequestCacheable() {
        CT_Request request = new CT_Request();
        request.actionName = testClassName;
        request.requestData = new Map<String, Object>();
        CT_Response response = CT_ProxyController.performRequestCacheable(request);

        Assert.isTrue(response.isSuccess);
        Assert.areEqual((String) response.result, 'success');
    }

    @IsTest
    static void testPerformRequestWithError() {
        CT_Request request = new CT_Request();
        request.actionName = 'CT_ProxyControllerTest.NotRealChildClassName';
        request.requestData = new Map<String, Object>();
        CT_Response response = CT_ProxyController.performRequest(request);

        Assert.isFalse(response.isSuccess);
    }

    @IsTest
    static void testPerformRequestWithCaughtError() {
        CT_Request request = new CT_Request();
        request.actionName = 'NotRealClassName';
        request.requestData = new Map<String, Object>();
        CT_Response response = CT_ProxyController.performRequest(request);

        Assert.isFalse(response.isSuccess);
    }

    public class GetTestClass extends CT_ActionController {

        public override CT_Response execute() {
            Map< String, Object> requestData = this.getRequestData();
            CT_Response response = new CT_Response().setResult('success').setIsSuccess(requestData.isEmpty());
            return response;
        }
    }
}
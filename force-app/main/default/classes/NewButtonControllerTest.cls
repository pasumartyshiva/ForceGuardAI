@IsTest
private class NewButtonControllerTest {
    @IsTest
    static void testBehavior() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new NewButtonControllerTestMock());
        NewButtonController controller = new NewButtonController();
        Test.stopTest();

        String layoutNamesByRtIdsInString = controller.getLayoutNamesByRtIdsInString();
        Assert.isNotNull(layoutNamesByRtIdsInString);
        Assert.isTrue(layoutNamesByRtIdsInString.contains('Contact Layout'));
    }

    private class NewButtonControllerTestMock implements HttpCalloutMock {

        public HttpResponse respond(HttpRequest param1) {
            HttpResponse response = new HttpResponse();
            response.setBody('{"records": [{"RecordTypeId": "Id","Layout": {"Name": "Contact Layout"}}]}');
            return response;
        }
    }
}
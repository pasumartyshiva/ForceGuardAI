@isTest
private class InvocableLegacyAESEncryptTest {

    private class TestHttpCalloutMockClass implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'ExpectedContentType');
            res.setBody('encryptedstring');
            return res;
        }
    }

    @isTest
    static void testAESEncrypt() {
        List<String> strings = new List<String>{'Test string', 'Another string'};
        Test.setMock(HttpCalloutMock.class, new TestHttpCalloutMockClass());
        Test.startTest();
        List<String> encryptedStrings = InvocableLegacyAESEncrypt.aesEncrypt(strings);
        Test.stopTest();
        System.assertEquals(strings.size(), encryptedStrings.size(), 'Number of encrypted strings should match the input');
    }
}
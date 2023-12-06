@isTest
public class ContentSuiteDocumentControllerTest {

    @isTest
    static void testApiCallToGetPDF() {
        // Test data setup
        String docId = 'sampleDocId';

        // Create a mock response
        HttpCalloutMock mock = new testHttpCalloutMockClass();
        Test.setMock(HttpCalloutMock.class, mock);

        // Call the method to be tested
        contentSuiteDocumentController.BlobWrapper result = contentSuiteDocumentController.apiCallToGetPDF(docId);

        // Assert the results
        System.assertEquals('ExpectedContentType', result.contentType);
        // Add more assertions based on your requirements
    }

    // Create a mock class for HTTP callout
    private class testHttpCalloutMockClass implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            // Create a mock HTTP response
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'ExpectedContentType');
            res.setBody('MockResponseBody');
            return res;
        }
    }
}
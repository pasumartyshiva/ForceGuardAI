public inherited sharing class HttpCallout {

    public static final String HTTP_REQUEST_KEY_VALUE_SEPARATOR = '=';
    public static final String HTTP_REQUEST_PARAMETER_SEPARATOR = '&';
    public static final String HTTP_REQUEST_PARAMETER_PREFIX = '?';
    public static final String HTTP_REQUEST_CONTENT_TYPE = 'Content-Type';
    public static final String HTTP_REQUEST_AUTHORIZATION = 'Authorization';
    public static final String ENCODING_SCHEME = 'UTF-8';
    public static final String PATH_SEPARATOR = '/';

    public static String restGet(String endPoint, String method, String sid) {
        try {
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setHeader(HTTP_REQUEST_AUTHORIZATION, 'Bearer ' + sid);
            request.setTimeout(60000);
            request.setEndpoint(endPoint);
            request.setMethod(method);
            HttpResponse response = http.send(request);
            return response.getBody();
        } catch (Exception ex) {
            System.debug('Exception in tooling API Call:' + ex.getMessage());
            return ex.getMessage();
        }
    }
}
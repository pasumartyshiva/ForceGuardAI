public with sharing class CT_Request {
    @AuraEnabled
    public String actionName { get; set; }
    @AuraEnabled
    public Map<String, Object> requestData { get; set; }
}
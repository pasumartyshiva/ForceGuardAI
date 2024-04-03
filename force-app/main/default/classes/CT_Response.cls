public with sharing class CT_Response {
    @AuraEnabled
    public Boolean isSuccess { get; private set; }
    @AuraEnabled
    public Object result { get; private set; }
    @AuraEnabled
    public String errorMessage { get; private set; }

    public CT_Response() {
        this.isSuccess = true;
    }

    public CT_Response setIsSuccess(Boolean isSuccess) {
        this.isSuccess = isSuccess;
        return this;
    }

    public CT_Response setResult(Object result) {
        this.result = result;
        return this;
    }

    public CT_Response setErrorMessage(String errorMessage) {
        this.errorMessage = errorMessage;
        return this;
    }
}
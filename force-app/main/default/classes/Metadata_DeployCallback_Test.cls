@IsTest
public with sharing class Metadata_DeployCallback_Test {

    @IsTest
    public static void Metadata_Test() {
        // Create a mock DeployResult
        Metadata.DeployResult mockResult = new Metadata.DeployResult();
        mockResult.success = true;

        // Create a mock DeployCallbackContext
        Metadata.DeployCallbackContext mockContext = new Metadata.DeployCallbackContext();

        // Instantiate the callback and call the handleResult method
        Metadata_DeployCallback callback = new Metadata_DeployCallback();
        callback.handleResult(mockResult, mockContext);
    }
}
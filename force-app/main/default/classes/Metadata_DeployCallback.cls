public class Metadata_DeployCallback implements Metadata.DeployCallback {
    public void handleResult(Metadata.DeployResult result, Metadata.DeployCallbackContext context) {
        Id jobId = context.getCallbackJobId();

        System.debug(result);
        System.debug(result.errorMessage);

        switch on (result.status) {
            when Succeeded {
                // Deployment was successful
                System.debug('Deployment was successful');
            }
            when SucceededPartial {
                // The deployment succeeded, but some components might not have been successfully deployed. Check Metadata.DeployResult for more details.
                System.debug('The deployment succeeded, but some components might not have been successfully deployed. Check Metadata.DeployResult for more details.');
            }
            when Failed {
                // Deployment was not successful
                System.debug('Deployment was not successful');
            }
            when Canceled {
                // Deployment was cancelled
                System.debug('Deployment was cancelled');
            }
            when Pending, InProgress, Canceling {
                // Queued or state changing
                System.debug('Queued or state changing');
            }
        }
    }
}
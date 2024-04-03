/**
 * @class          ProxyController
 * @description    Entry point for request from UI component to apex side
 * @author         Anton Antoniuk
 */

public with sharing class CT_ProxyController {

    public static final String IS_SUCCESS = 'isSuccess';
    public static final String RESULT_MSG = 'resultMsg';
    public static final String RESULT_LABEL = 'result';

    public static Map<String, Object> getDefaultResponse(){
        return new Map<String, Object>{
                IS_SUCCESS => false,
                RESULT_MSG => '',
                RESULT_LABEL => null
        };
    }

    public static CT_Response formResponse(Map<String, Object> responseData){
        CT_Response response = new CT_Response()
                .setResult(responseData.get(RESULT_LABEL))
                .setIsSuccess((Boolean) responseData.get(IS_SUCCESS))
                .setErrorMessage((String) responseData.get(RESULT_MSG));
        return response;
    }

    /**
     * @description Perform action from UI.
     * @param request CT_Response instance with requested data to perform action
     * @return CT_Response instance with result data
     */
    @AuraEnabled
    public static CT_Response performRequest(CT_Request request) {
        try {
            if (!verifyAccessToClass(request.actionName)) {
                return new CT_Response().setIsSuccess(false).setErrorMessage('Unfortunately, you don\'t have access to class ' + request.actionName);
            }
            CT_ActionController controller = (CT_ActionController) Type.forName(request.actionName).newInstance();
            controller.setRequestData(request.requestData);
            return controller.execute();
        } catch (Exception e) {
            return new CT_Response().setIsSuccess(false).setErrorMessage(e.getMessage());
        }
    }

    /**
     * @description Perform action from UI if action should be cacheable.
     * @param request CT_Response instance with requested data to perform action
     * @return CT_Response instance with result data
     */
    @AuraEnabled(Cacheable=true)
    public static CT_Response performRequestCacheable(CT_Request request) {
        return performRequest(request);
    }

    /**
     * @description Checking currect user access to apex class based on action name.
     * @param actionName String action name which contains parent class name
     * @return Boolean true if current user has access to class, false otherwise
     */
    private static Boolean verifyAccessToClass(String actionName) {
        String className = actionName.contains('.') ? actionName.substringBefore('.') : actionName;
        List<SetupEntityAccess> entityAccessList = [
                SELECT Id
                FROM SetupEntityAccess
                WHERE SetupEntityId IN (
                        SELECT Id
                        FROM ApexClass
                        WHERE Name = :className
                )
                AND ParentId IN (
                        SELECT PermissionSetId
                        FROM PermissionSetAssignment
                        WHERE AssigneeId = :UserInfo.getUserId()
                )
        ];
        if (entityAccessList.size() > 0) {
            return true;
        }
        return false;
    }
}
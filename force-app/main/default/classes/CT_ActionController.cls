/**
 * @class          CT_ActionController
 * @description    Abstract class to perform UI action
 */

public abstract class CT_ActionController {
    private Map<String, Object> requestData;
    /**
     * @description Store request data for action logic
     * @param  requestData Map of request data presented as key-value
     */
    public void setRequestData(Map<String, Object> requestData) {
        this.requestData = requestData;
    }

    /**
    * @description Obtain request data for action logic
    * @return Map<String, Object>
    **/
    public Map<String, Object> getRequestData() {
        return this.requestData;
    }
    /**
     * @description Method to preform action logic
     * @return   return CT_Response instance with result data
     */
    abstract public CT_Response execute();
}
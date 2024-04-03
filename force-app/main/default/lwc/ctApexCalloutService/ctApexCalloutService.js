import performRequest from "@salesforce/apex/CT_ProxyController.performRequest";
import performRequestCacheable from "@salesforce/apex/CT_ProxyController.performRequestCacheable";

class CtApexCalloutService {
    executeAction(request) {
        return new Promise((resolve, reject) => {
            performRequest({ request: request })
                .then(response => {
                    resolve(response);
                })
                .catch(error => {
                    reject(error);
                });
        });
    }
    executeCacheableAction(request) {
        return new Promise((resolve, reject) => {
            performRequestCacheable({ request: request })
                .then(response => {
                    resolve(response);
                })
                .catch(error => {
                    reject(error);
                });
        });
    }
}
const ApexCalloutServiceSingleton = new CtApexCalloutService();

Object.freeze(ApexCalloutServiceSingleton);
export default ApexCalloutServiceSingleton;
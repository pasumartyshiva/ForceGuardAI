/**
 * @description       : Package Action class for Filter Builder
 * @author            : Anton Antoniuk
**/
public with sharing class CT_FilterBuilderActionPackage {

    public class GetSObjectFieldsSelectOptions extends CT_ActionController {

        public override CT_Response execute() {
            CT_Response response = new CT_Response().setResult(CT_FilterBuilderActionService.getSObjectFieldsSelectOptions(this.getRequestData())).setIsSuccess(true);
            return response;
        }
    }

    public class GetSObjectFieldDescribe extends CT_ActionController {

        public override CT_Response execute() {
            CT_Response response = new CT_Response().setResult(CT_FilterBuilderActionService.describeField(this.getRequestData())).setIsSuccess(true);
            return response;
        }
    }

    public class ValidateSObjectFilters extends CT_ActionController {

        public override CT_Response execute() {
            String errorMsg = CT_FilterBuilderActionService.validateFilterItems(this.getRequestData());
            CT_Response response = new CT_Response().setIsSuccess(errorMsg == null).setErrorMessage(errorMsg);
            return response;
        }
    }

    public class GetSObjectFieldsDescribe extends CT_ActionController {

        public override CT_Response execute() {
            CT_Response response = new CT_Response().setResult(CT_FilterBuilderActionService.describeFields(this.getRequestData())).setIsSuccess(true);
            return response;
        }
    }
}
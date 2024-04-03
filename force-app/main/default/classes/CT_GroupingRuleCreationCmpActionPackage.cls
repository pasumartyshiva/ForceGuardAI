public without sharing class CT_GroupingRuleCreationCmpActionPackage {

    public class GetGroupingRuleItemsAndSObjectInfo extends CT_ActionController {

        public override CT_Response execute() {
            Map<String, Object> result = CT_GroupingRuleCreationCmpActionService.getGroupingRuleItemsAndSObjectInfo(this.getRequestData());
            return CT_ProxyController.formResponse(result);
        }
    }

    public class SaveGroupingRuleItemsAndSObjectInfo extends CT_ActionController {

        public override CT_Response execute() {
            Map<String, Object> result = CT_GroupingRuleCreationCmpActionService.saveGroupingRuleItemsAndSObjectInfo(this.getRequestData());
            return CT_ProxyController.formResponse(result);
        }
    }
}
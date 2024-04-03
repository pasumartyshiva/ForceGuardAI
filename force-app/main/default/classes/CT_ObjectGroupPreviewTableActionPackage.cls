public with sharing class CT_ObjectGroupPreviewTableActionPackage {

    public class GetTablePreviewSetting extends CT_ActionController {

        public override CT_Response execute() {
            Map<String, Object> result = CT_ObjectGroupPreviewTableActionService.getTablePreviewSetting(this.getRequestData());
            return CT_ProxyController.formResponse(result);
        }
    }

    public class SaveSelectedColumns extends CT_ActionController {

        public override CT_Response execute() {
            Map<String, Object> result = CT_ObjectGroupPreviewTableActionService.saveSelectedColumns(this.getRequestData());
            return CT_ProxyController.formResponse(result);
        }
    }

    public class SelectSObjectsByRuleItems extends CT_ActionController {

        public override CT_Response execute() {
            Map<String, Object> result = CT_ObjectGroupPreviewTableActionService.selectSObjectByItems(this.getRequestData());
            return CT_ProxyController.formResponse(result);
        }
    }

    public class SelectSObjectInTerritoriesForCurrentUser extends CT_ActionController {

        public override CT_Response execute() {
            Map<String, Object> result = CT_ObjectGroupPreviewTableActionService.selectSObjectInTerritoriesForCurrentUser(this.getRequestData());
            return CT_ProxyController.formResponse(result);
        }
    }

    public class AddManualGroupMember extends CT_ActionController {

        public override CT_Response execute() {
            Map<String, Object> result = CT_ObjectGroupPreviewTableActionService.addManualGroupMember(this.getRequestData());
            return CT_ProxyController.formResponse(result);
        }
    }

    public class DeleteManualGroupMember extends CT_ActionController {

        public override CT_Response execute() {
            Map<String, Object> result = CT_ObjectGroupPreviewTableActionService.deleteManualGroupMember(this.getRequestData());
            return CT_ProxyController.formResponse(result);
        }
    }

    public class RunGroupCalculation extends CT_ActionController {
        public override CT_Response execute() {
            Map<String, Object> result = CT_ObjectGroupPreviewTableActionService.runCalculation(this.getRequestData());
            return CT_ProxyController.formResponse(result);
        }
    }
}
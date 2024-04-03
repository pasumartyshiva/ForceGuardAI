({
    refresh: function () {
        $A.get('e.force:refreshView').fire();
        $A.get('e.force:closeQuickAction').fire();
    },

    close: function(){
        $A.get('e.force:closeQuickAction').fire();
    }
})
public without sharing class ViewZoneHierarchyController {
    private static final String EMPTY_VALUE_LABEL = 'open';
    private static final String DIRECT_LABEL {
        get {
            if (DIRECT_LABEL == null) {
                SObject sObj = (SObject) Type.forName('AccountContactRelation').newInstance();
                Map<String, SObjectField> sObjectFieldsByApiName = sObj.getSObjectType().getDescribe().fields.getMap();
                String fieldLabel = sObjectFieldsByApiName.get('isdirect').getDescribe().label;
                return ' (' + fieldLabel + ')';
            }
            return DIRECT_LABEL;
        }
        set;
    }

    @AuraEnabled(Cacheable=true)
    public static List<ZoneTreeItem> getZoneHierarchyById(Id sObjectId) {
        return buildManagementHierarchy(sObjectId);
    }

    private static List<ZoneTreeItem> buildManagementHierarchy(Id sObjectId) {
        List<Account> accounts = getAccounts(sObjectId);
        List<ZoneTreeItem> hierarchy = getHierarchy(accounts);
        if (sObjectId.getSobjectType() == Contact.SObjectType) {
            hierarchy = markDirectRelation(accounts, hierarchy);
            sortHierarchy(hierarchy);
        }
        return hierarchy;
    }

    private static List<Account> getAccounts(Id sObjectId) {
        List<Account> accounts = new List<Account>();
        if (sObjectId.getSobjectType() == Account.SObjectType) {
            accounts = getAccountByIds(sObjectId);
        } else if (sObjectId.getSobjectType() == Contact.SObjectType) {
            accounts = getAccountByContactIds(sObjectId);
        }
        return accounts;
    }

    private static List<ZoneTreeItem> getHierarchy(List<Account> accounts) {
        List<ZoneTreeItem> fullHierarchy = generateFullHierarchy(accounts);
        return spliceHierarchy(fullHierarchy);
    }

    private static List<ZoneTreeItem> generateFullHierarchy(List<Account> accounts) {
        List<ZoneTreeItem> hierarchy = new List<ZoneTreeItem>();

        for (Account acc : accounts) {
            String zoneLabel = acc.CT_Territory__r?.CT_Zone_Name__c;
            String zoneMetaText = ''
                    + (acc.CT_Territory__r?.CT_Zone_Manager__r?.Name == null ? EMPTY_VALUE_LABEL : acc.CT_Territory__r?.CT_Zone_Manager__r?.Name)
                    + ', ' + (acc.CT_Territory__r?.CT_Zone_Manager__r?.UserRole?.Name == null ? EMPTY_VALUE_LABEL : acc.CT_Territory__r?.CT_Zone_Manager__r?.UserRole?.Name);
            ZoneTreeItem zoneItem = new ZoneTreeItem('1', zoneLabel, zoneMetaText);

            String areaLabel = acc.CT_Territory__r?.CT_Area_Name__c;
            String areaMetaText = ''
                    + (acc.CT_Territory__r?.CT_Area_Manager__r?.Name == null ? EMPTY_VALUE_LABEL : acc.CT_Territory__r?.CT_Area_Manager__r?.Name)
                    + ', ' + (acc.CT_Territory__r?.CT_Area_Manager__r?.UserRole?.Name == null ? EMPTY_VALUE_LABEL : acc.CT_Territory__r?.CT_Area_Manager__r?.UserRole?.Name);
            ZoneTreeItem areaItem = new ZoneTreeItem('1', areaLabel, areaMetaText);

            String regionLabel = acc.CT_Territory__r?.CT_Region_Name__c;
            String regionMetaText = ''
                    + (acc.CT_Territory__r?.CT_Region_Manager__r?.Name == null ? EMPTY_VALUE_LABEL : acc.CT_Territory__r?.CT_Region_Manager__r?.Name)
                    + ', ' + (acc.CT_Territory__r?.CT_Region_Manager__r?.UserRole?.Name == null ? EMPTY_VALUE_LABEL : acc.CT_Territory__r?.CT_Region_Manager__r?.UserRole?.Name);
            ZoneTreeItem regionItem = new ZoneTreeItem('1', regionLabel, regionMetaText);

            String territoryLabel = acc.CT_Territory__r?.Name;
            String territoryMetaText = ''
                    + (acc.CT_Territory__r?.CT_Territory_Manager__r?.Name == null ? EMPTY_VALUE_LABEL : acc.CT_Territory__r?.CT_Territory_Manager__r?.Name)
                    + ', ' + (acc.CT_Territory__r?.CT_Territory_Manager__r?.UserRole?.Name == null ? EMPTY_VALUE_LABEL : acc.CT_Territory__r?.CT_Territory_Manager__r?.UserRole?.Name);
            ZoneTreeItem territoryItem = new ZoneTreeItem('1', territoryLabel, territoryMetaText);

            zoneItem.items.add(areaItem);
            areaItem.items.add(regionItem);
            regionItem.items.add(territoryItem);
            hierarchy.add(zoneItem);
        }
        return hierarchy;
    }

    private static List<ZoneTreeItem> spliceHierarchy(List<ZoneTreeItem> itemsToSplice) {
        List<ZoneTreeItem> splicedItems = spliceSameTreeItems(itemsToSplice);
        for (ZoneTreeItem splicedItem : splicedItems) {
            splicedItem.items = spliceHierarchy(splicedItem.items);
        }
        return splicedItems;
    }

    private static List<ZoneTreeItem> spliceSameTreeItems(List<ZoneTreeItem> itemsToSplice) {
        List<ZoneTreeItem> splicedItems = new List<ZoneTreeItem>();
        for (ZoneTreeItem treeItem : itemsToSplice) {
            Boolean isUnique = true;
            Integer copyInteger;
            for (Integer i = 0; i < splicedItems.size(); i++) {
                if (treeItem.isParametersEquals(splicedItems[i])) {
                    isUnique = false;
                    copyInteger = i;
                }
            }
            if (isUnique) {
                splicedItems.add(treeItem);
            } else if (!treeItem.items.isEmpty()) {
                splicedItems[copyInteger].items.addAll(treeItem.items);
            }
        }
        return splicedItems;
    }

    private static List<ZoneTreeItem> markDirectRelation(List<Account> accounts, List<ZoneTreeItem> hierarchy) {
        Account directAccount;
        for (Account acc : accounts) {
            if (!acc.AccountContactRelations.isEmpty()) {
                directAccount = acc;
                break;
            }
        }
        if (directAccount == null) return hierarchy;
        ZoneTreeItem directHierarchy = generateFullHierarchy(new List<Account>{
                directAccount
        })[0];

        for (ZoneTreeItem hierarchyItem : hierarchy) {
            if (isDirectRelation(directHierarchy, hierarchyItem)) break;
        }

        return hierarchy;
    }

    private static Boolean isDirectRelation(ZoneTreeItem directHierarchyItem, ZoneTreeItem hierarchyItem) {
        Boolean isDirectRelation = false;
        if (!hierarchyItem.isParametersEquals(directHierarchyItem)) return false;
        if (hierarchyItem.items.isEmpty()) {
            hierarchyItem.label += DIRECT_LABEL;
            return true;
        }

        for (ZoneTreeItem childTreeItem : hierarchyItem.items) {
            if (isDirectRelation(directHierarchyItem.items[0], childTreeItem)) {
                hierarchyItem.label += DIRECT_LABEL;
                isDirectRelation = true;
                break;
            }
        }

        return isDirectRelation;
    }

    private static void sortHierarchy(List<ZoneTreeItem> hierarchy) {
        if (hierarchy.isEmpty()) return;
        ZoneTreeItem buffItem;
        for (Integer i = 0; i < hierarchy.size() - 1; i++) {
            for (Integer j = i + 1; j < hierarchy.size(); j++) {
                if (hierarchy[j].label.contains(DIRECT_LABEL)
                        || (!hierarchy[i].label.contains(DIRECT_LABEL) && hierarchy[i].label.toLowerCase() > hierarchy[j].label.toLowerCase())) {
                    buffItem = hierarchy[i];
                    hierarchy[i] = hierarchy[j];
                    hierarchy[j] = buffItem;
                }
            }
        }

        for (ZoneTreeItem childHierarchyItem : hierarchy) {
            sortHierarchy(childHierarchyItem.items);
        }
    }

    private static List<Account> getAccountByIds(Id sObjectId) {
        return [
                SELECT
                        CT_Territory__r.Name,
                        CT_Territory__r.CT_Territory_Manager__r.Name,
                        CT_Territory__r.CT_Territory_Manager__r.UserRole.Name,
                        CT_Territory__r.CT_Region_Name__c,
                        CT_Territory__r.CT_Region_Manager__r.Name,
                        CT_Territory__r.CT_Region_Manager__r.UserRole.Name,
                        CT_Territory__r.CT_Area_Name__c,
                        CT_Territory__r.CT_Area_Manager__r.Name,
                        CT_Territory__r.CT_Area_Manager__r.UserRole.Name,
                        CT_Territory__r.CT_Zone_Name__c,
                        CT_Territory__r.CT_Zone_Manager__r.Name,
                        CT_Territory__r.CT_Zone_Manager__r.UserRole.Name
                FROM Account
                WHERE Id = :sObjectId
                AND CT_Territory__r.Name != NULL
                AND CT_Territory__r.CT_Region_Name__c != NULL
                AND CT_Territory__r.CT_Area_Name__c != NULL
                AND CT_Territory__r.CT_Zone_Name__c != NULL
        ];
    }

    private static List<Account> getAccountByContactIds(Id sObjectId) {
        return [
                SELECT
                        CT_Territory__r.Name,
                        CT_Territory__r.CT_Territory_Manager__r.Name,
                        CT_Territory__r.CT_Territory_Manager__r.UserRole.Name,
                        CT_Territory__r.CT_Region_Name__c,
                        CT_Territory__r.CT_Region_Manager__r.Name,
                        CT_Territory__r.CT_Region_Manager__r.UserRole.Name,
                        CT_Territory__r.CT_Area_Name__c,
                        CT_Territory__r.CT_Area_Manager__r.Name,
                        CT_Territory__r.CT_Area_Manager__r.UserRole.Name,
                        CT_Territory__r.CT_Zone_Name__c,
                        CT_Territory__r.CT_Zone_Manager__r.Name,
                        CT_Territory__r.CT_Zone_Manager__r.UserRole.Name,
                        (
                                SELECT Id
                                FROM AccountContactRelations
                                WHERE IsDirect = TRUE
                                AND ContactId = :sObjectId
                        )
                FROM Account
                WHERE Id IN (
                        SELECT AccountId
                        FROM AccountContactRelation
                        WHERE ContactId = :sObjectId
                        AND IsActive = TRUE
                )
                AND CT_Territory__r.Name != NULL
                AND CT_Territory__r.CT_Region_Name__c != NULL
                AND CT_Territory__r.CT_Area_Name__c != NULL
                AND CT_Territory__r.CT_Zone_Name__c != NULL
        ];
    }

    public class ZoneTreeItem {
        @AuraEnabled
        public String label { get; set; }
        @AuraEnabled
        public String name { get; set; }
        @AuraEnabled
        public String metatext { get; set; }
        @AuraEnabled
        public Boolean disabled { get; set; }
        @AuraEnabled
        public Boolean expanded { get; set; }
        @AuraEnabled
        public List<ZoneTreeItem> items { get; set; }

        public ZoneTreeItem(String name, String label, String metatext) {
            this.name = name;
            this.label = label;
            this.metatext = metatext;
            this.items = new List<ZoneTreeItem>();
            this.expanded = true;
        }

        public Boolean isParametersEquals(ZoneTreeItem itemToCompare) {
            return this.name.equals(itemToCompare.name)
                    && this.metatext.equals(itemToCompare.metatext);
        }
    }
}
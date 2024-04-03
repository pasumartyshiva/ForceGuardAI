@IsTest
public class ViewZoneHierarchyControllerTest {

    @TestSetup
    public static void createTerritories() {
        CT_Territory_Hierarchy__c hierarchy = new CT_Territory_Hierarchy__c(
                CT_Territory_Name__c = 'Territory',
                CT_Region_Name__c = 'Region',
                CT_Area_Name__c = 'Area',
                CT_Zone_Name__c = 'Zone'
        );
        insert hierarchy;
    }

    @IsTest
    static void testGetTerritoryTree() {
        CT_Territory_Hierarchy__c territory = [
                SELECT CT_Territory_Name__c,
                        CT_Region_Name__c, CT_Area_Name__c, CT_Zone_Name__c
                FROM CT_Territory_Hierarchy__c
                LIMIT 1
        ];
        Account account = new Account(Name = 'test account', CT_Territory__c = territory.Id);
        insert account;
        List<ViewZoneHierarchyController.ZoneTreeItem> zoneTree = ViewZoneHierarchyController.getZoneHierarchyById(account.Id);

        System.assertEquals(1, zoneTree.size());
    }

    @IsTest
    static void testGetContactTerritoryTree() {
        CT_Territory_Hierarchy__c territory = [
                SELECT CT_Territory_Name__c,
                        CT_Region_Name__c, CT_Area_Name__c, CT_Zone_Name__c
                FROM CT_Territory_Hierarchy__c
                LIMIT 1
        ];
        Account account = new Account(Name = 'test account', CT_Territory__c = territory.Id);
        insert account;
//        Account account2 = new Account(Name = 'test account', CT_Territory__c = territory.Id);
//        insert account2;
        List<Contact> contacts = TestUtils.prepareContacts(account.Id, 1);
        insert contacts;

//        insert new AccountContactRelation(AccountId = account.Id, ContactId = contacts[0].Id, IsActive = true);

        List<ViewZoneHierarchyController.ZoneTreeItem> zoneTree = ViewZoneHierarchyController.getZoneHierarchyById(contacts[0].Id);

        System.assertEquals(1, zoneTree.size());
    }

    @IsTest
    static void testGetTerritoryTreeNoIdMatch() {
        Boolean exceptionCaught = false;
        List<ViewZoneHierarchyController.ZoneTreeItem> zoneTree;

        try {
            zoneTree = ViewZoneHierarchyController.getZoneHierarchyById('1234');
        } catch (Exception e) {
            exceptionCaught = true;
        }

        System.assertEquals(null, zoneTree);
        System.assert(exceptionCaught);
    }
}
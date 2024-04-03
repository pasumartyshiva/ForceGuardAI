@IsTest
private class CT_RecordTypeHelperTest {

    @IsTest
    public static void testGetObjectRts() {
        SObject account = (SObject) Type.forName('Account').newInstance();
        Map<Id, RecordType> rtByIds = new CT_RecordTypeHelper().getObjectRts(account.getSObjectType());

        Assert.isFalse(rtByIds.isEmpty());

        String masterRtId = CT_RecordTypeHelper.getRTByDevName('Account', 'Master');
        Assert.isTrue(rtByIds.containsKey(masterRtId));
    }

    @IsTest
    public static void testGetRTMappingDevName() {
        Map<String, Schema.RecordTypeInfo> rtMapByDevNameUpperCased = CT_RecordTypeHelper.getRTMappingDevName('Contact');

        Assert.isFalse(rtMapByDevNameUpperCased.isEmpty());
        Assert.isTrue(rtMapByDevNameUpperCased.containsKey('MASTER'));
    }

    @IsTest
    public static void testGetRTByDevName() {
        SObject contact = (SObject) Type.forName('Contact').newInstance();
        Id masterRtId = new CT_RecordTypeHelper().getRTByDevName(contact.getSObjectType(), 'Master');

        Assert.isNotNull(masterRtId);

        Map<Id, RecordTypeInfo> recordTypeInfosById = contact.getSObjectType().getDescribe().getRecordTypeInfosById();
        Assert.isTrue(recordTypeInfosById.get(masterRtId).isMaster());
    }

    @IsTest
    public static void testGetRTNameById() {
        SObject opportunity = (SObject) Type.forName('Opportunity').newInstance();
        Map<Id, RecordTypeInfo> recordTypeInfosById = opportunity.getSObjectType().getDescribe().getRecordTypeInfosById();

        Id masterRtId;
        for (RecordTypeInfo recordTypeInfo : recordTypeInfosById.values()) {
            if (recordTypeInfo.isMaster()) {
                masterRtId = recordTypeInfo.getRecordTypeId();
            }
        }

        String rtDevName = new CT_RecordTypeHelper().getRTNameById(opportunity.getSObjectType(), masterRtId);
        Assert.isNotNull(rtDevName);
        Assert.areEqual('Master', rtDevName);
    }
}
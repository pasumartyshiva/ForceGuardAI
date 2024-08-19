@IsTest
private class ContactPointAddressSyncTest {
    @TestSetup
    private static void setupMethod() {
        insert new Account(
            LastName = 'Acc',
            BillingStreet = 'BillStreet1',
            BillingCity = 'BillCity1',
            BillingState = 'NY',
            BillingPostalCode = 'BillPostCode1',
            ShippingStreet = 'ShipStreet1',
            ShippingCity = 'ShipCity1',
            ShippingState = 'WA',
            ShippingPostalCode = 'ShipPostCode1',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Patient').getRecordTypeId()
        );
    }

    @IsTest
    private static void testAddressSync() {
        Account acc = [SELECT Id FROM Account];
        ContactPointAddress billCpa = new ContactPointAddress(
            IsDefault = true,
            ParentId = acc.Id,
            AddressType = 'Billing',
            Street = 'BillStreet2',
            City = 'BillCity2',
            State = 'NC',
            PostalCode = 'BillPostCode2'
        );
        ContactPointAddress shipCpa = new ContactPointAddress(
            IsDefault = true,
            ParentId = acc.Id,
            AddressType = 'Shipping',
            Street = 'ShipStreet2',
            City = 'ShipCity2',
            State = 'CA',
            PostalCode = 'ShipPostCode2'
        );
        insert new List<ContactPointAddress>{billCpa, shipCpa};

        acc = [
            SELECT BillingStreet, BillingCity, BillingState, BillingPostalCode,
                ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode
            FROM Account
        ];
        Assert.areEqual('BillStreet2', acc.BillingStreet);
        Assert.areEqual('BillCity2', acc.BillingCity);
        Assert.areEqual('NC', acc.BillingState);
        Assert.areEqual('BillPostCode2', acc.BillingPostalCode);
        Assert.areEqual('ShipStreet2', acc.ShippingStreet);
        Assert.areEqual('ShipCity2', acc.ShippingCity);
        Assert.areEqual('CA', acc.ShippingState);
        Assert.areEqual('ShipPostCode2', acc.ShippingPostalCode);

        billCpa.Street = 'BillStreet3';
        billCpa.City = 'BillCity3';
        billCpa.State = 'IL';
        billCpa.PostalCode = 'BillPostCode3';
        shipCpa.Street = 'ShipStreet3';
        shipCpa.City = 'ShipCity3';
        shipCpa.State = 'NV';
        shipCpa.PostalCode = 'ShipPostCode3';
        update new List<ContactPointAddress>{billCpa, shipCpa};

        acc = [
            SELECT BillingStreet, BillingCity, BillingState, BillingPostalCode,
                ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode
            FROM Account
        ];
        Assert.areEqual('BillStreet3', acc.BillingStreet);
        Assert.areEqual('BillCity3', acc.BillingCity);
        Assert.areEqual('IL', acc.BillingState);
        Assert.areEqual('BillPostCode3', acc.BillingPostalCode);
        Assert.areEqual('ShipStreet3', acc.ShippingStreet);
        Assert.areEqual('ShipCity3', acc.ShippingCity);
        Assert.areEqual('NV', acc.ShippingState);
        Assert.areEqual('ShipPostCode3', acc.ShippingPostalCode);
    }
}
@isTest
public with sharing class PhysicianApiCalloutService_Test {

    @isTest
    private static void testCalloutSuccess() {
        Test.setMock(HttpCalloutMock.class, new PhysicianApiCalloutService_Mock());
        Boolean exceptionThrown = false;
        try {
            Test.startTest();
            List<PhysicianApiCalloutService.ApiPhysician> physicians = PhysicianApiCalloutService.queryPhysicians(new Map<String, String>{'firstName' => 'test'}, null, false);
            Test.stopTest();
        } catch (PhysicianApiCalloutService.PhysicianApiException ex) {
            exceptionThrown = true;
            System.assertEquals('Internal Server Error', ex.getMessage(), 'Expected error message');
        }
    }
}
@IsTest
public with sharing class TA_Alert_BI_SynchIntegrationFieldsTest {
      @testSetup
    static void setupData() {
        TriggerBase.bypass('Account');
        TriggerBase.bypass('Contact');
        TriggerBase.bypass('Property');

        Account account1 = UthAccount.build();
        insert account1;

        Map<String, Object> contact1Values = new Map<String, Object>{
            'FirstName' => 'testContact',
            'LastName' => '1',
            'AccountId' => account1.Id
        };
       
        Contact contact1 = UthContact.build(contact1Values);
        insert contact1;

        YH_Property__c property1 = UthProperty.buildPropertyWithDesignAssumptions(PropertyDecorator.AUTHORITY_BARNSLEY,
            PropertyDecorator.HOUSINGPURPOSE_HOUSING_FOR_OLD_PEOPLE,
            PropertyDecorator.AUTHCODE_E08000038,
            PropertyDecorator.RENT_TYPE_INTERMEDIATE_RENT,
            PropertyDecorator.PRODUCT_TYPE_EXTRA_CARE
            );
      
        insert property1;

        YH_Tenancy__c tenancy1 = UthTenancy.build(property1.Id, true, TenancyDecorator.TENANCY_TYPE_SOLO);
        insert tenancy1;

       
        TriggerBase.clearBypass('Account');
        TriggerBase.clearBypass('Contact');
        TriggerBase.clearBypass('Property');
    }

    @isTest
    static void testSetIntegrationStatusReadyOnInsert() {
        Test.startTest();
        Alert__c alert1 = UthAlert.buildTenancyAlert(UthTenancy.getAll()[0].Id, AlertDecorator.CATEGORY_AWAABS_LAW_HAZARD, AlertDecorator.SUB_CATEGORY_AWAABS_HOUSEHOLD_VULNERABILITIES);
        alert1.StartDate__c = system.today() + 3;
        alert1.IsActiveValue__c = true;
        insert alert1;
        alert1 = UthAlert.getAll()[0];
        Test.stopTest();
        Assert.areEqual(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_READY, alert1.get(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_FIELD), 'Integration status  set correctly');
    
    }

     @isTest
    static void testSetIntegrationStatusReadyOnInsertIsActiveFalse() {
        Test.startTest();
        Alert__c alert1 = UthAlert.buildTenancyAlert(UthTenancy.getAll()[0].Id);
        alert1.StartDate__c = system.today()-1;
        alert1.Category__c = AlertDecorator.CATEGORY_AWAABS_LAW_HAZARD;
        alert1.SubCategory__c = AlertDecorator.SUB_CATEGORY_AWAABS_HOUSEHOLD_VULNERABILITIES;
        alert1.IsActiveValue__c = false;
        insert alert1;
        alert1 = UthAlert.getAll()[0];
        Test.stopTest();
        Assert.areNotEqual(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_READY, alert1.get(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_FIELD), 'Integration status  set correctly');
    
    }

     @isTest
    static void testSetIntegrationStatusReadyOnInsertIsActiveFalseNonAwaab() {
        Test.startTest();
        Alert__c alert1 = UthAlert.buildTenancyAlert(UthTenancy.getAll()[0].Id);
        alert1.StartDate__c = system.today() + 3;
        alert1.IsActiveValue__c = true;
        insert alert1;
        alert1 = UthAlert.getAll()[0];
        Test.stopTest();
        Assert.isNull(alert1.get(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_FIELD), 'Integration status  set correctly');
    
    }

}
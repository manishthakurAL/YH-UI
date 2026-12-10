@isTest
public with sharing class TA_Alert_BU_SynchIntegrationFieldsTest {
     @testSetup
    static void setupData() {
        TriggerBase.bypass('Account');
        TriggerBase.bypass('Contact');
        TriggerBase.bypass('Property');
        TriggerBase.bypass('Alert__c');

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

        Alert__c alert1 = UthAlert.buildTenancyAlert(tenancy1.Id, AlertDecorator.CATEGORY_AWAABS_LAW_HAZARD, AlertDecorator.SUB_CATEGORY_AWAABS_HOUSEHOLD_VULNERABILITIES);
        alert1.StartDate__c = system.today() + 3;
        alert1.IsActiveValue__c = true;
        insert alert1;
        
        TriggerBase.clearBypass('Account');
        TriggerBase.clearBypass('Contact');
        TriggerBase.clearBypass('Property');
        TriggerBase.clearBypass('Alert__c');
    }


    @isTest
    static void testSetIntegrationStatusSynched() {
        Alert__c alert1 = UthAlert.getAll()[0];
        Test.startTest();
        alert1.StartDate__c = system.today() + 7;
        alert1.ISActiveValue__c = false;
        alert1.IntegrationStatus__c = SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_SYNCHED;
        Database.update(alert1,  AccessLevel.SYSTEM_MODE);
        Test.stopTest();
        alert1 = UthAlert.getAll()[0];
        Assert.areEqual(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_READY, alert1.get(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_FIELD), 'Integration status not set correctly');
        
    }

      @isTest
    static void testSetIntegrationStatusManuallySynched() {
        Alert__c alert1 = UthAlert.getAll()[0];
        Test.startTest();
        alert1.ISActiveValue__c = false;
        alert1.IntegrationStatus__c = SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_IN_MANUALLY_SYNCHED;
        Database.update(alert1,  AccessLevel.SYSTEM_MODE);
        Test.stopTest();
        alert1 = UthAlert.getAll()[0];
        Assert.areEqual(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_READY, alert1.get(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_FIELD), 'Integration status not set correctly');
        
    }

    @isTest
    static void testSetIntegrationStatusReadyOnUpdateInitialStatusInProgress() {
        Alert__c alert1 = UthAlert.getAll()[0];
        Test.startTest();
        alert1.ISActiveValue__c = false;
        alert1.IntegrationStatus__c = SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_IN_PROGRESS;
        Database.update(alert1,  AccessLevel.SYSTEM_MODE);
        Test.stopTest();
        alert1 = UthAlert.getAll()[0];
        Assert.areEqual(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_IN_PROGRESS_FURUPD, alert1.get(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_FIELD), 'Integration status not set correctly');
        
    }

    @isTest
    static void testSetIntegrationStatusReadyOnUpdateInitialStatusInProgressFurtherUpdate() {
        Alert__c alert1 = UthAlert.getAll()[0];
        Test.startTest();
        alert1.ISActiveValue__c = false;
        alert1.IntegrationStatus__c = SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_IN_PROGRESS_FURUPD;
        Database.update(alert1,  AccessLevel.SYSTEM_MODE);
        Test.stopTest();
        alert1 = UthAlert.getAll()[0];
        Assert.areEqual(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_IN_PROGRESS_FURUPD, alert1.get(SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_FIELD), 'Integration status not set correctly');
        
    } 
}
@isTest
public with sharing class AlertControllerTest {
    @isTest
    static void getAllConfigsReturnsPersonAccountConfigs() {
        Test.startTest();
        List<AlertConfig__mdt> configs = AlertController.getAllConfigs('Person Account View');
        Test.stopTest();

        Assert.isFalse(configs.isEmpty(), 'Person Account View configs should not be empty');
        for (AlertConfig__mdt config : configs) {
            Assert.areEqual('Person Account View', config.UIType__c, 'Only the requested view type should be returned');
            Assert.isNotNull(config.GroupOrder__c, 'Group order should be populated so groups sort correctly: ' + config.DeveloperName);
        }
    }

    @isTest
    static void getAllConfigsReturnsNothingForUnknownView() {
        Test.startTest();
        List<AlertConfig__mdt> configs = AlertController.getAllConfigs('Unknown View');
        Test.stopTest();

        Assert.isTrue(configs.isEmpty(), 'An unknown view type should return no configs');
    }

    @isTest
    static void getAllConfigsKeepsViewTypesApartInOneTransaction() {
        Test.startTest();
        List<AlertConfig__mdt> personAccountConfigs = AlertController.getAllConfigs('Person Account View');
        List<AlertConfig__mdt> workOrderConfigs = AlertController.getAllConfigs('Work Order View');
        List<AlertConfig__mdt> personAccountAgain = AlertController.getAllConfigs('Person Account View');
        Test.stopTest();

        Assert.isFalse(workOrderConfigs.isEmpty(), 'Work Order View configs should not be empty');
        for (AlertConfig__mdt config : workOrderConfigs) {
            Assert.areEqual('Work Order View', config.UIType__c, 'A second view type must not get the first view type\'s cached configs');
        }
        Assert.areEqual(personAccountConfigs, personAccountAgain, 'A repeated view type should return the cached configs');
        Assert.areEqual(2, AlertController.configsByViewType.size(), 'Each view type should be cached separately');
    }
}
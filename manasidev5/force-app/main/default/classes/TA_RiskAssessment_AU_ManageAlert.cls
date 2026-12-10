public with sharing class TA_RiskAssessment_AU_ManageAlert implements TriggerAction.AfterUpdate {

    public void afterUpdate(List<RiskAssessment__c> newList, List<RiskAssessment__c> oldList){
        ManageAlertBasedOnSobjectFactory.getInstance(newList.getSObjectType())?.setUpAlerts(newList, oldList);
    }
}
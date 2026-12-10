public with sharing class TA_Alert_BU_SynchIntegrationFields implements TriggerAction.BeforeUpdate {
    public void beforeUpdate(List<Alert__c> newList, List<Alert__c> oldList){        
        SObjectRecordChangeDetectorManager sobjectRecordChangeDetectorInstance = new SObjectRecordChangeDetectorManager(newList, new Map<Id, Alert__c>(oldList));
        sobjectRecordChangeDetectorInstance.identifySynchChanges();
        sobjectRecordChangeDetectorInstance.synchIntegrationStatus();
        sobjectRecordChangeDetectorInstance.clearLastSynchDirection();
    }
}
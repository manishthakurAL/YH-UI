public with sharing class TA_Alert_BI_SynchIntegrationFields implements TriggerAction.BeforeInsert {
    public void beforeInsert(List<Alert__c> newList){        
        SObjectRecordChangeDetectorManager sobjectRecordChangeDetectorInstance = new SObjectRecordChangeDetectorManager(newList, new Map<Id, Alert__c>());
        sobjectRecordChangeDetectorInstance.identifySynchChanges();
        sobjectRecordChangeDetectorInstance.synchIntegrationStatus();
        sobjectRecordChangeDetectorInstance.clearLastSynchDirection();
    }
}
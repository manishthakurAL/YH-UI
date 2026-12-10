trigger RiskPriorityMatrixTrigger on RiskPriorityMatrix__c (before update) {
    new MetadataTriggerHandler().run();
}
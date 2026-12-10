trigger RiskAssessmentTrigger on RiskAssessment__c (
    before update,
    after update
) {
    new MetadataTriggerHandler().run();
}
public with sharing class TA_RiskAssessment_BU_OnSubmission implements TriggerAction.BeforeUpdate {
    public void beforeUpdate(List<RiskAssessment__c> newList, List<RiskAssessment__c> oldList){
        Map<Id, RiskAssessment__c> oldMap = new Map<Id, RiskAssessment__c>(oldList);
        List<RiskAssessment__c> manualPriorityRecords = new List<RiskAssessment__c>();
        List<RiskAssessment__c> automaticPriorityRecords = new List<RiskAssessment__c>();
        for(RiskAssessment__c newRARec : newList){
            if(isSubmitted(newRARec, oldMap.get(newRARec.Id))){
                setReportedIndicators(newRARec);
                newRARec.Dateriskassessmentcompleted__c = Date.today();
                if(newRARec.HazardReportedBySurveyor__c == true){
                    manualPriorityRecords.add(newRARec);
                } else {
                    automaticPriorityRecords.add(newRARec);
                }
            }
        }

        if(!manualPriorityRecords.isEmpty()){
            assignManualPriority(manualPriorityRecords);
        }
        if(!automaticPriorityRecords.isEmpty()){
            assignAutomaticPriority(automaticPriorityRecords);
        }
    }

    private Boolean isSubmitted(RiskAssessment__c newRARec, RiskAssessment__c oldRARec){
        return newRARec.Status__c == RiskAssessmentDecorator.STATUS_SUBMITTED && 
                oldRARec.Status__c == RiskAssessmentDecorator.STATUS_DRAFT;
    }

    private void setReportedIndicators(RiskAssessment__c raRec){
        if(String.isBlank(raRec.HouseholdVulnerabilities__c) || 
                    raRec.HouseholdVulnerabilities__c == RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_NONE){
            raRec.HouseholdVulnerabilitiesReported__c = 
                    RiskAssessmentDecorator.HH_VULNERABILITIES_REPORTED_NONE;
        } else {
            raRec.HouseholdVulnerabilitiesReported__c = 
                    RiskAssessmentDecorator.HH_VULNERABILITIES_REPORTED_ONE_OR_MORE;
        }

        if(String.isBlank(raRec.AffectedFacilities__c) || 
                    raRec.AffectedFacilities__c == RiskAssessmentDecorator.AFFECTED_FACILITIES_NONE){
            raRec.AffectedFacilitiesReported__c = 
                    RiskAssessmentDecorator.AFFECTED_FACILITIES_REPORTED_NO;
        } else {
            raRec.AffectedFacilitiesReported__c = 
                    RiskAssessmentDecorator.AFFECTED_FACILITIES_REPORTED_YES;
        }
    }

    private void assignManualPriority(List<RiskAssessment__c> raRecords){
        for(RiskAssessment__c raRec : raRecords){
            raRec.AssignedPriority__c = raRec.ManuallyAssignedPriority__c;
        }
    }

    private void assignAutomaticPriority(List<RiskAssessment__c> raRecords){
        for(RiskAssessment__c raRec : raRecords){
            new HazardPriorityDeterminationService(raRec).populateRuleKeyAndFildsUsedForPriority();
        }
        new HazardPriorityDeterminationService(raRecords).determineAndAssignPriority();
    }
}
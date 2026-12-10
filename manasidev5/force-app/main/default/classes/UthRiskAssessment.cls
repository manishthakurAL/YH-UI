@isTest
public class UthRiskAssessment {
    public static RiskAssessment__c buildExcessColdHeatingNotWorking(Id caseId, String householdVulnerabilities){
        return new RiskAssessment__c(
            Case__c = caseId,
            HazardType__c = RiskAssessmentDecorator.HAZARD_TYPE_EXCESS_COLD,
            HazardConditionsPresent__c = RiskAssessmentDecorator.CONDITION_HEATING_NOT_WORKING,
            HazardSubType__c = RiskAssessmentDecorator.SUB_TYPE_HEATING_NOT_WORKING,
            HouseholdVulnerabilities__c = householdVulnerabilities,
            Status__c = RiskAssessmentDecorator.STATUS_DRAFT
        );
    }

    public static List<RiskAssessment__c> insertDraftAndSubmit(List<RiskAssessment__c> riskAssessments){
        insert riskAssessments;
        submit(riskAssessments);
        return riskAssessments;
    }

    public static RiskAssessment__c insertDraftAndSubmit(RiskAssessment__c riskAssessment){
        return insertDraftAndSubmit(new List<RiskAssessment__c>{ riskAssessment })[0];
    }

    public static void submit(List<RiskAssessment__c> riskAssessments){
        List<RiskAssessment__c> submittedRiskAssessments = new List<RiskAssessment__c>();
        for (RiskAssessment__c riskAssessment : riskAssessments) {
            submittedRiskAssessments.add(new RiskAssessment__c(Id = riskAssessment.Id, Status__c = RiskAssessmentDecorator.STATUS_SUBMITTED));
        }
        update submittedRiskAssessments;
    }

    public static RiskAssessment__c buildECHeatingNotWorking(Id caseId, Boolean useFakeId,
            String hazardType, String hazardSubType, 
            String status, String issueNewlyIdentified,
            String previouslyReported, String householdVulnerabilities, String customerImpactRating,
            String sleepingArrangementImpacted, String alternativeHeatingAvailable, String keyAreasCanBeHeated) {
        RiskAssessment__c record = new RiskAssessment__c();
        record.Case__c = caseId;
        if(useFakeId){
            record.Id = TriggerTestUtility.getFakeId(RiskAssessment__c.SObjectType);
        }
        record.HazardType__c = hazardType;
        record.HazardSubType__c = hazardSubType;
        record.Status__c = status;
        record.IssueNewlyIdentified__c = issueNewlyIdentified;
        record.PreviouslyReported__c = previouslyReported;
        record.HouseholdVulnerabilities__c = householdVulnerabilities;
        record.CustomerImpactRating__c = customerImpactRating;
        record.SleepingArrangementImpacted__c = sleepingArrangementImpacted;
        record.AlternativeHeatingAvailable__c = alternativeHeatingAvailable;
        record.KeyAreasCanBeHeated__c = keyAreasCanBeHeated;
        return record;
    }

    public static RiskAssessment__c buildDHPests(Id caseId, Boolean useFakeId,
            String hazardType, String hazardSubType, 
            String status, String issueNewlyIdentified, String previouslyReported, 
            String householdVulnerabilities, String customerImpactRating, String pestTypes) {
        RiskAssessment__c record = new RiskAssessment__c();
        record.Case__c = caseId;
        if(useFakeId){
            record.Id = TriggerTestUtility.getFakeId(RiskAssessment__c.SObjectType);
        }
        record.HazardType__c = hazardType;
        record.HazardSubType__c = hazardSubType;
        record.Status__c = status;
        record.IssueNewlyIdentified__c = issueNewlyIdentified;
        record.PreviouslyReported__c = previouslyReported;
        record.HouseholdVulnerabilities__c = householdVulnerabilities;
        record.CustomerImpactRating__c = customerImpactRating;
        record.PestTypes__c = pestTypes;
        return record;
    }

    public static RiskAssessment__c getById(Id riskAssessmentId){
        return Database.query('SELECT '+
            String.join(new List<String>(RiskAssessment__c.getSObjectType().getDescribe().fields.getMap().keySet()), ',') +
            ' FROM RiskAssessment__c' +
            ' WHERE Id = :riskAssessmentId'
        );
    }

    public static List<RiskAssessment__c> getAll(){
        return Database.query('SELECT '+
            String.join(new List<String>(RiskAssessment__c.getSObjectType().getDescribe().fields.getMap().keySet()), ',') +
            ' FROM RiskAssessment__c'
        );
    }
}
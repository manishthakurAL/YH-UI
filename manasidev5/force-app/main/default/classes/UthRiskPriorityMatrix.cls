@isTest
public with sharing class UthRiskPriorityMatrix {
    public static RiskPriorityMatrix__c buildECHeatingNotWorking(String hazardType, String hazardSubType, 
            String status, String issueNewlyIdentified,
            String previouslyReported, String householdVulnerabilitiesReported, String customerImpactRating,
            String sleepingArrangementImpacted, String alternativeHeatingAvailable, String keyAreasCanBeHeated,
            String priorityToBeAssigned) {
        RiskPriorityMatrix__c record = new RiskPriorityMatrix__c();
        record.HazardType__c = hazardType;
        record.HazardSubType__c = hazardSubType;
        record.Status__c = status;
        record.IssueNewlyIdentified__c = issueNewlyIdentified;
        record.PreviouslyReported__c = previouslyReported;
        record.HouseholdVulnerabilitiesReported__c = householdVulnerabilitiesReported;
        record.CustomerImpactRating__c = customerImpactRating;
        record.SleepingArrangementImpacted__c = sleepingArrangementImpacted;
        record.AlternativeHeatingAvailable__c = alternativeHeatingAvailable;
        record.KeyAreasCanBeHeated__c = keyAreasCanBeHeated;
        record.PriorityToBeAssigned__c = priorityToBeAssigned;
        return record;
    }

    public static RiskPriorityMatrix__c buildDHPests(String hazardType, String hazardSubType, 
            String status, String issueNewlyIdentified, String previouslyReported, 
            String householdVulnerabilitiesReported, String customerImpactRating, String pestTypes,
            String priorityToBeAssigned) {
        RiskPriorityMatrix__c record = new RiskPriorityMatrix__c();
        record.HazardType__c = hazardType;
        record.HazardSubType__c = hazardSubType;
        record.Status__c = status;
        record.IssueNewlyIdentified__c = issueNewlyIdentified;
        record.PreviouslyReported__c = previouslyReported;
        record.HouseholdVulnerabilitiesReported__c = householdVulnerabilitiesReported;
        record.CustomerImpactRating__c = customerImpactRating;
        record.PestTypes__c = pestTypes;
        record.PriorityToBeAssigned__c = priorityToBeAssigned;
        return record;
    }

    public static void assignFakeId(RiskPriorityMatrix__c rpmRec){
        rpmRec.Id = TriggerTestUtility.getFakeId(RiskPriorityMatrix__c.SObjectType);
    }
}
@isTest
public with sharing class TA_RiskAssessment_BU_OnSubmissionTest {

    @TestSetup
    static void makeData(){
        setupRiskPriorityMatrixRecordsInBulk();
    } 
    
    @isTest
    static void onRiskAssessmentSubmissionTest(){
        List<RiskAssessment__c> oldList = new List<RiskAssessment__c>(); 
        setupRiskAssessmentRecordsInBulk(oldList, null, true);
        List<RiskAssessment__c> newList = new List<RiskAssessment__c>();
        Integer i = 0;
        for(RiskAssessment__c oldRec : oldList){
            RiskAssessment__c newRec = oldRec.clone(true, true);
            if(i != 4){
                newRec.Status__c = RiskAssessmentDecorator.STATUS_SUBMITTED;
            }
            newList.add(newRec);
            ++i;
        }

        List<String> expectedRuleKeys = new List<String>{
            'yes|yes|one or more|5 - very high|yes|no|no',
            'no|yes|none|3 - medium|bed bugs',
            'no|no|none|3 - medium|bed bugs',
            'no|yes|one or more|3 - medium|bed bugs'
        };
        
        Test.startTest();
        TA_RiskAssessment_BU_OnSubmission taRA = new TA_RiskAssessment_BU_OnSubmission();
        taRA.beforeUpdate(newList, oldList);
        Test.stopTest();

        i = 0;
        for(RiskAssessment__c rec : newList){
            if(i == 0){
                System.Assert.areEqual(rec.Dateriskassessmentcompleted__c, Date.today(), 'Date Risk Assessment Completed must be set to today');
                System.Assert.areEqual(RiskAssessmentDecorator.HH_VULNERABILITIES_REPORTED_ONE_OR_MORE, 
                            rec.HouseholdVulnerabilitiesReported__c, 'Incorrect Houshold Vulnerabilities Reported');
                System.Assert.areEqual(false, String.isBlank(rec.FieldSetName__c), 'Field Set Name must be set');
                System.Assert.areEqual(expectedRuleKeys[i], rec.RuleKey__c, 'Rule Key is incorrect');
                testFieldsUsed(rec);
                System.Assert.areEqual(false, String.isBlank(rec.MatchedRiskPriorityMatrixRecord__c), 'Matched Risk Priority Matrix Record cannot be blank');
                System.Assert.areEqual(RiskAssessmentDecorator.ASSIGNED_PRIORITY_EMERGENCY, rec.AssignedPriority__c, 'Incorrect Assigned Priority');
            } else if(i == 3){
                System.Assert.areEqual(rec.Dateriskassessmentcompleted__c, Date.today(), 'Date Risk Assessment Completed must be set to today');
                System.Assert.areEqual(RiskAssessmentDecorator.HH_VULNERABILITIES_REPORTED_ONE_OR_MORE, 
                            rec.HouseholdVulnerabilitiesReported__c, 'Incorrect Houshold Vulnerabilities Reported');
                System.Assert.areEqual(false, String.isBlank(rec.FieldSetName__c), 'Field Set Name must be set');
                System.Assert.areEqual(expectedRuleKeys[i], rec.RuleKey__c, 'Rule Key is incorrect');
                testFieldsUsed(rec);
                System.Assert.areEqual(true, String.isBlank(rec.MatchedRiskPriorityMatrixRecord__c), 'Matched Risk Priority Matrix Record must be blank');
                System.Assert.areEqual(true, String.isBlank(rec.AssignedPriority__c), 'Incorrect Assigned Priority');
            } else if(i == 1){
                System.Assert.areEqual(rec.Dateriskassessmentcompleted__c, Date.today(), 'Date Risk Assessment Completed must be set to today');
                System.Assert.areEqual(RiskAssessmentDecorator.HH_VULNERABILITIES_REPORTED_NONE, 
                            rec.HouseholdVulnerabilitiesReported__c, 'Incorrect Houshold Vulnerabilities Reported');
                System.Assert.areEqual(false, String.isBlank(rec.FieldSetName__c), 'Field Set Name must be set');
                System.Assert.areEqual(expectedRuleKeys[i], rec.RuleKey__c, 'Rule Key is incorrect');
                testFieldsUsed(rec);
                System.Assert.areEqual(false, String.isBlank(rec.MatchedRiskPriorityMatrixRecord__c), 'Matched Risk Priority Matrix Record cannot be blank');
                System.Assert.areEqual(RiskAssessmentDecorator.ASSIGNED_PRIORITY_SIGNIFICANT, rec.AssignedPriority__c, 'Incorrect Assigned Priority');
            } else if(i == 2){
                System.Assert.areEqual(rec.Dateriskassessmentcompleted__c, Date.today(), 'Date Risk Assessment Completed must be set to today');
                System.Assert.areEqual(RiskAssessmentDecorator.HH_VULNERABILITIES_REPORTED_NONE, 
                            rec.HouseholdVulnerabilitiesReported__c, 'Incorrect Houshold Vulnerabilities Reported');
                System.Assert.areEqual(false, String.isBlank(rec.FieldSetName__c), 'Field Set Name must be set');
                System.Assert.areEqual(expectedRuleKeys[i], rec.RuleKey__c, 'Rule Key is incorrect');
                testFieldsUsed(rec);
                System.Assert.areEqual(false, String.isBlank(rec.MatchedRiskPriorityMatrixRecord__c), 'Matched Risk Priority Matrix Record cannot be blank');
                System.Assert.areEqual(RiskAssessmentDecorator.ASSIGNED_PRIORITY_EMERGENCY, rec.AssignedPriority__c, 'Incorrect Assigned Priority');
            } else if(i == 4){
                System.Assert.isNull(rec.Dateriskassessmentcompleted__c, 'Date Risk Assessment should not be populated');
                System.Assert.areEqual(true,  String.isBlank(rec.HouseholdVulnerabilitiesReported__c), 
                            'Houshold Vulnerabilities Reported shouldn not be populated');
                System.Assert.areEqual(true, String.isBlank(rec.FieldSetName__c), 'Field Set Name must be blank');
                System.Assert.areEqual(true, String.isBlank(rec.RuleKey__c), 'Rule Key must be blank');
                System.Assert.areEqual(true, String.isBlank(rec.FieldsandQuestionsUsed__c), 'Fields and Questions Used must be blank');
                System.Assert.areEqual(true, String.isBlank(rec.MatchedRiskPriorityMatrixRecord__c), 'Matched Risk Priority Matrix Record must be blank');
                System.Assert.areEqual(true, String.isBlank(rec.AssignedPriority__c), 'Incorrect Assigned Priority');
            }
            ++i;
        }
    }

    @isTest
    static void affectedFacilitiesReportedOnSubmissionTest(){
        List<String> affectedFacilitiesList = new List<String>{
            null,
            RiskAssessmentDecorator.AFFECTED_FACILITIES_NONE,
            RiskAssessmentDecorator.AFFECTED_FACILITIES_TOILET + ';' + RiskAssessmentDecorator.AFFECTED_FACILITIES_BASIN,
            RiskAssessmentDecorator.AFFECTED_FACILITIES_TOILET
        };
        List<String> expectedAffectedFacilitiesReported = new List<String>{
            RiskAssessmentDecorator.AFFECTED_FACILITIES_REPORTED_NO,
            RiskAssessmentDecorator.AFFECTED_FACILITIES_REPORTED_NO,
            RiskAssessmentDecorator.AFFECTED_FACILITIES_REPORTED_YES,
            null
        };

        List<RiskAssessment__c> oldList = new List<RiskAssessment__c>();
        List<RiskAssessment__c> newList = new List<RiskAssessment__c>();
        for(Integer i = 0; i < affectedFacilitiesList.size(); ++i){
            RiskAssessment__c oldRec = UthRiskAssessment.buildDHPests(
                null,
                true,
                RiskAssessmentDecorator.HAZARD_TYPE_DOMESTIC_HYGINE,
                RiskAssessmentDecorator.HAZARD_SUB_TYPE_DH_PESTS,
                RiskAssessmentDecorator.STATUS_DRAFT,
                RiskAssessmentDecorator.ISSUE_NEWLY_IDENTIFIED_NO,
                RiskAssessmentDecorator.PREVIOUSLY_REPORTED_YES,
                RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_NONE,
                RiskAssessmentDecorator.CUSTOMER_IMPACT_RATING_3_MEDIUM,
                RiskAssessmentDecorator.PEST_TYPES_BED_BUGS
            );
            oldRec.AffectedFacilities__c = affectedFacilitiesList[i];
            oldList.add(oldRec);

            RiskAssessment__c newRec = oldRec.clone(true, true);
            if(expectedAffectedFacilitiesReported[i] != null){
                newRec.Status__c = RiskAssessmentDecorator.STATUS_SUBMITTED;
            }
            newList.add(newRec);
        }

        Test.startTest();
        new TA_RiskAssessment_BU_OnSubmission().beforeUpdate(newList, oldList);
        Test.stopTest();

        System.Assert.areEqual(expectedAffectedFacilitiesReported[0], newList[0].AffectedFacilitiesReported__c,
                'Affected Facilities Reported must be No when no facilities are selected');
        System.Assert.areEqual(expectedAffectedFacilitiesReported[1], newList[1].AffectedFacilitiesReported__c,
                'Affected Facilities Reported must be No when None is selected');
        System.Assert.areEqual(expectedAffectedFacilitiesReported[2], newList[2].AffectedFacilitiesReported__c,
                'Affected Facilities Reported must be Yes when one or more facilities are selected');
        System.Assert.isNull(newList[3].AffectedFacilitiesReported__c,
                'Affected Facilities Reported must not be populated when the Risk Assessment is not submitted');
    }

    @isTest
    static void surveyorManualPriorityOnSubmissionTest(){
        TriggerBase.bypass('Account');
        TriggerBase.bypass('Contact');

        Account account = UthAccount.build();
        insert account;

        Contact contact = UthContact.build(account.Id);
        insert contact;

        TriggerBase.clearBypass('Account');
        TriggerBase.clearBypass('Contact');

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        Case surveyorCase = UthCase.setPriorityChangeReason(UthCase.setReportedBySurveyor(UthCase.buildAwaabsLawHazardCase(contact.Id, 
                CaseDecorator.PRIORITY_EMERGENCY, DateTime.newInstance(2026, 9, 28, 10, 0, 0))));
        Case customerCase = UthCase.setPriorityChangeReason(UthCase.buildAwaabsLawHazardCase(contact.Id, 
                CaseDecorator.PRIORITY_EMERGENCY, DateTime.newInstance(2026, 9, 28, 10, 0, 0)));
        insert new List<Case>{ surveyorCase, customerCase };

        List<RiskAssessment__c> recList = new List<RiskAssessment__c>();
        for(Case caseRecord : new List<Case>{ surveyorCase, customerCase }){
            RiskAssessment__c rec = UthRiskAssessment.buildDHPests(
                caseRecord.Id,
                false,
                RiskAssessmentDecorator.HAZARD_TYPE_DOMESTIC_HYGINE,
                RiskAssessmentDecorator.HAZARD_SUB_TYPE_DH_PESTS,
                RiskAssessmentDecorator.STATUS_DRAFT,
                RiskAssessmentDecorator.ISSUE_NEWLY_IDENTIFIED_NO,
                RiskAssessmentDecorator.PREVIOUSLY_REPORTED_YES,
                RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_NONE,
                RiskAssessmentDecorator.CUSTOMER_IMPACT_RATING_3_MEDIUM,
                RiskAssessmentDecorator.PEST_TYPES_BED_BUGS
            );
            rec.ManuallyAssignedPriority__c = RiskAssessmentDecorator.ASSIGNED_PRIORITY_SLIGHT;
            recList.add(rec);
        }
        insert recList;

        Test.startTest();
        UthRiskAssessment.submit(recList);
        Test.stopTest();
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());

        Map<Id, RiskAssessment__c> riskAssessmentById = new Map<Id, RiskAssessment__c>(UthRiskAssessment.getAll());
        Map<Id, Case> caseById = new Map<Id, Case>(UthCase.getAll());
        for(RiskAssessment__c rec : recList){
            RiskAssessment__c savedRec = riskAssessmentById.get(rec.Id);
            Boolean isSurveyor = rec.Case__c == surveyorCase.Id;
            System.Assert.areEqual(isSurveyor, savedRec.HazardReportedBySurveyor__c, 'Incorrect Hazard Reported By Surveyor');
            System.Assert.areEqual(isSurveyor ? RiskAssessmentDecorator.ASSIGNED_PRIORITY_SLIGHT : RiskAssessmentDecorator.ASSIGNED_PRIORITY_SIGNIFICANT,
                    savedRec.AssignedPriority__c, 'Assigned Priority must be the Manually Assigned Priority for a surveyor, otherwise from the Risk Priority Matrix');
            System.Assert.areEqual(isSurveyor, String.isBlank(savedRec.MatchedRiskPriorityMatrixRecord__c),
                    'Matched Risk Priority Matrix Record must be blank only for a surveyor');
            System.Assert.areEqual(isSurveyor, String.isBlank(savedRec.RuleKey__c), 'Rule Key must be blank only for a surveyor');
            System.Assert.areEqual(isSurveyor, String.isBlank(savedRec.FieldsandQuestionsUsed__c),
                    'Fields and Questions Used must be blank only for a surveyor');
            System.Assert.areEqual(RiskAssessmentDecorator.HH_VULNERABILITIES_REPORTED_NONE, savedRec.HouseholdVulnerabilitiesReported__c,
                    'Incorrect Houshold Vulnerabilities Reported');
            System.Assert.areEqual(Date.today(), savedRec.Dateriskassessmentcompleted__c, 'Date Risk Assessment Completed must be set to today');
            System.Assert.areEqual(isSurveyor ? CaseDecorator.PRIORITY_SLIGHT : CaseDecorator.PRIORITY_SIGNIFICANT, caseById.get(rec.Case__c).Priority,
                    'Case Priority must be the Assigned Priority');
        }
    }

    @isTest
    static void triggerCoverageTest(){
        TriggerBase.bypass('Account');
        TriggerBase.bypass('Contact');

        Account account = UthAccount.build();
        insert account;

        Contact contact = UthContact.build(account.Id);
        insert contact;

        TriggerBase.clearBypass('Account');
        TriggerBase.clearBypass('Contact');

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        List<Case> caseList = new List<Case>();
        for(Integer i = 0; i < 5; ++i){
            caseList.add(UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, 
                    CaseDecorator.PRIORITY_EMERGENCY, DateTime.newInstance(2026, 9, 28, 10, 0, 0)));
        }
        insert caseList;
        List<RiskAssessment__c> recList = new List<RiskAssessment__c>();
        setupRiskAssessmentRecordsInBulk(recList, caseList, false);
        insert recList;

        for(RiskAssessment__c rec : recList){
            rec.Status__c = RiskAssessmentDecorator.STATUS_SUBMITTED;
        }
        Test.startTest();
        Database.update(recList, AccessLevel.SYSTEM_MODE);
        Test.stopTest();
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());

        for(RiskAssessment__c rec : UthRiskAssessment.getAll()){
            System.Assert.areEqual(RiskAssessmentDecorator.STATUS_SUBMITTED, rec.Status__c, 'Status must be Submitted');
            System.Assert.areEqual(rec.Dateriskassessmentcompleted__c, Date.today(), 'Date Risk Assessment Completed must be set to today');
        }
    }

    private static void testFieldsUsed(RiskAssessment__c rec){
        System.Assert.areEqual(true, rec.FieldsandQuestionsUsed__c.contains(HazardPriorityDeterminationService.HAZARD_TYPE_LABEL),
                'Hazard Type Label is missing');
        System.Assert.areEqual(true, rec.FieldsandQuestionsUsed__c.contains(rec.HazardType__c),
                'Hazard Type is missing');
        System.Assert.areEqual(true, rec.FieldsandQuestionsUsed__c.contains(HazardPriorityDeterminationService.HAZARD_SUB_TYPE_LABEL),
                'Hazard Sub Type Label is missing');
        System.Assert.areEqual(true, rec.FieldsandQuestionsUsed__c.contains(rec.HazardSubType__c),
                'Hazard Sub Type is missing');
        System.Assert.areEqual(true, rec.FieldsandQuestionsUsed__c.contains(HazardPriorityDeterminationService.FS_NAME_LABEL),
                'Field Set Label is missing');
        System.Assert.areEqual(true, rec.FieldsandQuestionsUsed__c.contains(HazardPriorityDeterminationService.VERSION_NAME_LABEL),
                'Version Name Label is missing');
        System.Assert.areEqual(true, rec.FieldsandQuestionsUsed__c.contains(HazardPriorityDeterminationService.CAPTURED_ON_LABEL),
                'Captured On Label is missing');
        System.Assert.areEqual(true, rec.FieldsandQuestionsUsed__c.contains(HazardPriorityDeterminationService.CAPTURED_BY_LABEL),
                'Captured By Label is missing');

        List<Schema.DescribeFieldResult> fieldInfoList = 
                HazardPriorityDeterminationService.fieldInfoListByHazardSubType.get(rec.HazardSubType__c);
        System.Assert.areEqual(true, rec.FieldsandQuestionsUsed__c.contains(
                                    HazardPriorityDeterminationService.FIELDS_USED_LABEL + fieldInfoList.size()),
                'Fields Used Label is missing');
        
        Integer count = 1;
        for(Schema.DescribeFieldResult field : fieldInfoList) {
            System.Assert.areEqual(true, rec.FieldsandQuestionsUsed__c.contains(
                                    count + HazardPriorityDeterminationService.FIELD_API_NAME_LABEL + field.getName()),
                'Field API Name is incorrect');
            System.Assert.areEqual(true, rec.FieldsandQuestionsUsed__c.contains(
                                    HazardPriorityDeterminationService.FIELD_LABEL + field.getLabel()),
                'Field Label is incorrect');
            System.Assert.areEqual(true, rec.FieldsandQuestionsUsed__c.contains(
                                    HazardPriorityDeterminationService.QUESTION_ASKED_LABEL),
                'Field Help Text must not be present');
            ++count;
        }
    }

    private static void setupRiskAssessmentRecordsInBulk(List<RiskAssessment__c> recList, List<Case> caseList, Boolean useFakeId){
        recList.add(UthRiskAssessment.buildECHeatingNotWorking(
            caseList?.get(0).Id,
            useFakeId,
            RiskAssessmentDecorator.HAZARD_TYPE_EXCESS_COLD, 
            RiskAssessmentDecorator.HAZARD_SUB_TYPE_EC_HEATING_NOW_WORKING, 
            RiskAssessmentDecorator.STATUS_DRAFT, 
            RiskAssessmentDecorator.ISSUE_NEWLY_IDENTIFIED_YES,
            RiskAssessmentDecorator.PREVIOUSLY_REPORTED_YES,
            (RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_CHILDREN_UNDER_5  + ';' +
                    RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_PREGNANCY),
            RiskAssessmentDecorator.CUSTOMER_IMPACT_RATING_5_VERY_HIGH,
            RiskAssessmentDecorator.SLEEPING_ARRANGEMENT_IMPACTED_YES,
            RiskAssessmentDecorator.ALTERNATIVE_HEATING_AVAILABLE_NO, 
            RiskAssessmentDecorator.KEY_AREAS_CAN_BE_HEATED_NO
        ));

        recList.add(UthRiskAssessment.buildDHPests(
            caseList?.get(1).Id,
            useFakeId,
            RiskAssessmentDecorator.HAZARD_TYPE_DOMESTIC_HYGINE, 
            RiskAssessmentDecorator.HAZARD_SUB_TYPE_DH_PESTS, 
            RiskAssessmentDecorator.STATUS_DRAFT, 
            RiskAssessmentDecorator.ISSUE_NEWLY_IDENTIFIED_NO,
            RiskAssessmentDecorator.PREVIOUSLY_REPORTED_YES,
            RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_NONE, 
            RiskAssessmentDecorator.CUSTOMER_IMPACT_RATING_3_MEDIUM,
            RiskAssessmentDecorator.PEST_TYPES_BED_BUGS
        ));

        recList.add(UthRiskAssessment.buildDHPests(
            caseList?.get(2).Id,
            useFakeId,
            RiskAssessmentDecorator.HAZARD_TYPE_DOMESTIC_HYGINE, 
            RiskAssessmentDecorator.HAZARD_SUB_TYPE_DH_PESTS, 
            RiskAssessmentDecorator.STATUS_DRAFT, 
            RiskAssessmentDecorator.ISSUE_NEWLY_IDENTIFIED_NO,
            RiskAssessmentDecorator.PREVIOUSLY_REPORTED_NO,
            null, 
            RiskAssessmentDecorator.CUSTOMER_IMPACT_RATING_3_MEDIUM,
            RiskAssessmentDecorator.PEST_TYPES_BED_BUGS
        ));

        recList.add(UthRiskAssessment.buildDHPests(
            caseList?.get(3).Id,
            useFakeId,
            RiskAssessmentDecorator.HAZARD_TYPE_DOMESTIC_HYGINE, 
            RiskAssessmentDecorator.HAZARD_SUB_TYPE_DH_PESTS, 
            RiskAssessmentDecorator.STATUS_DRAFT, 
            RiskAssessmentDecorator.ISSUE_NEWLY_IDENTIFIED_NO,
            RiskAssessmentDecorator.PREVIOUSLY_REPORTED_YES,
            RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_CHILDREN_UNDER_5, 
            RiskAssessmentDecorator.CUSTOMER_IMPACT_RATING_3_MEDIUM,
            RiskAssessmentDecorator.PEST_TYPES_BED_BUGS
        ));
        
        recList.add(UthRiskAssessment.buildECHeatingNotWorking(
            caseList?.get(4).Id,
            useFakeId,
            RiskAssessmentDecorator.HAZARD_TYPE_EXCESS_COLD, 
            RiskAssessmentDecorator.HAZARD_SUB_TYPE_EC_HEATING_NOW_WORKING, 
            RiskAssessmentDecorator.STATUS_DRAFT, 
            RiskAssessmentDecorator.ISSUE_NEWLY_IDENTIFIED_NO,
            RiskAssessmentDecorator.PREVIOUSLY_REPORTED_YES,
            (RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_CHILDREN_UNDER_5  + ';' +
                    RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_PREGNANCY),
            RiskAssessmentDecorator.CUSTOMER_IMPACT_RATING_5_VERY_HIGH,
            RiskAssessmentDecorator.SLEEPING_ARRANGEMENT_IMPACTED_YES,
            RiskAssessmentDecorator.ALTERNATIVE_HEATING_AVAILABLE_NO, 
            RiskAssessmentDecorator.KEY_AREAS_CAN_BE_HEATED_NO
        ));
    }

    public static void setupRiskPriorityMatrixRecordsInBulk(){
        List<RiskPriorityMatrix__c> recordList = new List<RiskPriorityMatrix__c>();
        recordList.add(UthRiskPriorityMatrix.buildECHeatingNotWorking(
            RiskPriorityMatrixDecorator.HAZARD_TYPE_EXCESS_COLD, 
            RiskPriorityMatrixDecorator.HAZARD_SUB_TYPE_EC_HEATING_NOW_WORKING, 
            RiskPriorityMatrixDecorator.STATUS_DRAFT, 
            RiskPriorityMatrixDecorator.ISSUE_NEWLY_IDENTIFIED_YES,
            RiskPriorityMatrixDecorator.PREVIOUSLY_REPORTED_YES,
            RiskPriorityMatrixDecorator.HH_VULNERABILITIES_REPORTED_ONE_OR_MORE, 
            RiskPriorityMatrixDecorator.CUSTOMER_IMPACT_RATING_5_VERY_HIGH,
            RiskPriorityMatrixDecorator.SLEEPING_ARRANGEMENT_IMPACTED_YES,
            RiskPriorityMatrixDecorator.ALTERNATIVE_HEATING_AVAILABLE_NO, 
            RiskPriorityMatrixDecorator.KEY_AREAS_CAN_BE_HEATED_NO,
            RiskPriorityMatrixDecorator.PRIORITY_TO_BE_ASSIGENED_EMERGENCY
        ));

        recordList.add(UthRiskPriorityMatrix.buildDHPests(
            RiskPriorityMatrixDecorator.HAZARD_TYPE_DOMESTIC_HYGINE, 
            RiskPriorityMatrixDecorator.HAZARD_SUB_TYPE_DH_PESTS, 
            RiskPriorityMatrixDecorator.STATUS_DRAFT, 
            RiskPriorityMatrixDecorator.ISSUE_NEWLY_IDENTIFIED_NO,
            RiskPriorityMatrixDecorator.PREVIOUSLY_REPORTED_YES,
            RiskPriorityMatrixDecorator.HH_VULNERABILITIES_REPORTED_NONE, 
            RiskPriorityMatrixDecorator.CUSTOMER_IMPACT_RATING_3_MEDIUM,
            RiskPriorityMatrixDecorator.PEST_TYPES_BED_BUGS,
            RiskPriorityMatrixDecorator.PRIORITY_TO_BE_ASSIGENED_SIGNIFICANT
        ));

        recordList.add(UthRiskPriorityMatrix.buildDHPests(
            RiskPriorityMatrixDecorator.HAZARD_TYPE_DOMESTIC_HYGINE, 
            RiskPriorityMatrixDecorator.HAZARD_SUB_TYPE_DH_PESTS, 
            RiskPriorityMatrixDecorator.STATUS_DRAFT, 
            RiskPriorityMatrixDecorator.ISSUE_NEWLY_IDENTIFIED_NO,
            RiskPriorityMatrixDecorator.PREVIOUSLY_REPORTED_NO,
            RiskPriorityMatrixDecorator.HH_VULNERABILITIES_REPORTED_NONE, 
            RiskPriorityMatrixDecorator.CUSTOMER_IMPACT_RATING_3_MEDIUM,
            RiskPriorityMatrixDecorator.PEST_TYPES_BED_BUGS,
            RiskPriorityMatrixDecorator.PRIORITY_TO_BE_ASSIGENED_EMERGENCY
        ));

        recordList.add(UthRiskPriorityMatrix.buildECHeatingNotWorking(
            RiskPriorityMatrixDecorator.HAZARD_TYPE_EXCESS_COLD, 
            RiskPriorityMatrixDecorator.HAZARD_SUB_TYPE_EC_HEATING_NOW_WORKING, 
            RiskPriorityMatrixDecorator.STATUS_DRAFT, 
            RiskPriorityMatrixDecorator.ISSUE_NEWLY_IDENTIFIED_NO,
            RiskPriorityMatrixDecorator.PREVIOUSLY_REPORTED_YES,
            RiskPriorityMatrixDecorator.HH_VULNERABILITIES_REPORTED_NONE, 
            RiskPriorityMatrixDecorator.CUSTOMER_IMPACT_RATING_5_VERY_HIGH,
            RiskPriorityMatrixDecorator.SLEEPING_ARRANGEMENT_IMPACTED_YES,
            RiskPriorityMatrixDecorator.ALTERNATIVE_HEATING_AVAILABLE_NO, 
            RiskPriorityMatrixDecorator.KEY_AREAS_CAN_BE_HEATED_NO,
            RiskPriorityMatrixDecorator.PRIORITY_TO_BE_ASSIGENED_SIGNIFICANT
        ));
        insert recordList;

        for(RiskPriorityMatrix__c rec : recordList){
            rec.Status__c = RiskPriorityMatrixDecorator.STATUS_ACTIVE;
        }
        update recordList;
    }
}
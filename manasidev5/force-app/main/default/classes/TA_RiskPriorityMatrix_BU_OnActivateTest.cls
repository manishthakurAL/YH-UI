@isTest
public with sharing class TA_RiskPriorityMatrix_BU_OnActivateTest {
    @isTest
    static void onRiskPriorityMatricesActivationTest(){
        List<RiskPriorityMatrix__c> oldList = new List<RiskPriorityMatrix__c>();
        setupRiskPriorityMatrixRecordsInBulk(oldList);
        List<RiskPriorityMatrix__c> newList = new List<RiskPriorityMatrix__c>();
        Integer i = 0;
        for(RiskPriorityMatrix__c oldRec : oldList){
            UthRiskPriorityMatrix.assignFakeId(oldRec);
            RiskPriorityMatrix__c newRec = oldRec.clone(true, true);
            if(i != 2){
                newRec.Status__c = RiskPriorityMatrixDecorator.STATUS_ACTIVE;
            }
            newList.add(newRec);
            ++i;
        }

        List<String> expectedRuleKeys = new List<String>{
            'yes|yes|one or more|5 - very high|yes|no|no',
            'no|yes|none|3 - medium|bed bugs'
        };

        Test.startTest();
        TA_RiskPriorityMatrix_BU_OnActivation taRPP = new TA_RiskPriorityMatrix_BU_OnActivation();
        taRPP.beforeUpdate(newList, oldList);
        Test.stopTest();

        i = 0;
        for(RiskPriorityMatrix__c rec : newList){
            if(i != 2){
                System.Assert.areEqual(true, rec.ActivationStartDate__c != null, 'Activation Start Date must be set');
                System.Assert.areEqual(UserInfo.getUserId(), rec.ActivatedBy__c, 'Activated By must be set');
                System.Assert.areEqual(false, String.isBlank(rec.FieldSetName__c), 'Field Set Name must be set');
                System.Assert.areEqual(expectedRuleKeys[i], rec.RuleKey__c, 'Rule Key is incorrect');
                testFieldsUsed(rec);
            } else{
                System.Assert.areEqual(true, rec.ActivationStartDate__c == null, 'Activation Start Date must not be set');
                System.Assert.areEqual(null, rec.ActivatedBy__c, 'Activated By must not be set');
                System.Assert.areEqual(true, String.isBlank(rec.FieldSetName__c), 'Field Set Name must be blank');
                System.Assert.areEqual(true, String.isBlank(rec.RuleKey__c), 'Rule Key must be blank');
                System.Assert.areEqual(true, String.isBlank(rec.FieldsandQuestionsUsed__c), 'Fields and Questions Used must be blank');
            }
            ++i;
        }
    }
    
    @isTest
    static void onRiskPriorityMatricesDeactivationTest(){
        List<RiskPriorityMatrix__c> oldList = new List<RiskPriorityMatrix__c>();
        setupRiskPriorityMatrixRecordsInBulk(oldList);
        List<RiskPriorityMatrix__c> newList = new List<RiskPriorityMatrix__c>();
        Integer i = 0;
        for(RiskPriorityMatrix__c oldRec : oldList){
            UthRiskPriorityMatrix.assignFakeId(oldRec);
            oldRec.Status__c = RiskPriorityMatrixDecorator.STATUS_ACTIVE;
            RiskPriorityMatrix__c newRec = oldRec.clone(true, true);
            if(i != 2){
                newRec.Status__c = RiskPriorityMatrixDecorator.STATUS_INACTIVE;
            }
            newList.add(newRec);
            ++i;
        }

        Test.startTest();
        TA_RiskPriorityMatrix_BU_OnActivation taRPP = new TA_RiskPriorityMatrix_BU_OnActivation();
        taRPP.beforeUpdate(newList, oldList);
        Test.stopTest();

        i = 0;
        for(RiskPriorityMatrix__c rec : newList){
            if(i != 2){
                System.Assert.areEqual(true, rec.ActivationEndDate__c != null, 'Activation End Date must be set');
                System.Assert.areEqual(UserInfo.getUserId(), rec.DeactivatedBy__c, 'Deactivated By must be set');
            } else{
                System.Assert.areEqual(true, rec.ActivationEndDate__c == null, 'Activation End Date must not be set');
                System.Assert.areEqual(null, rec.DeactivatedBy__c, 'Deactivated By must not be set');
            }
            ++i;
        }
    }

    private static void testFieldsUsed(RiskPriorityMatrix__c rec){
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
            System.Assert.areEqual(false, rec.FieldsandQuestionsUsed__c.contains(
                                    HazardPriorityDeterminationService.QUESTION_ASKED_LABEL),
                'Field Help Text must not be present');
            ++count;
        }
    }

    public static void setupRiskPriorityMatrixRecordsInBulk(List<RiskPriorityMatrix__c> oldList){
        oldList.add(UthRiskPriorityMatrix.buildECHeatingNotWorking(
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

        oldList.add(UthRiskPriorityMatrix.buildDHPests(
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
        
        oldList.add(UthRiskPriorityMatrix.buildECHeatingNotWorking(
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
    }
}
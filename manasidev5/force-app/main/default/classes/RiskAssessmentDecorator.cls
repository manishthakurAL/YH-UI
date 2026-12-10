public with sharing class RiskAssessmentDecorator {
    public static final String STATUS_DRAFT = 'Draft';
    public static final String STATUS_SUBMITTED = 'Submitted';

    public static final String HOUSEHOLD_VULNERABILITIES_NONE = 'None';
    public static final String HOUSEHOLD_VULNERABILITIES_CHILDREN_UNDER_5 = 'Children Under 5';
    public static final String HOUSEHOLD_VULNERABILITIES_DEMENTIA = 'Dementia';
    public static final String HOUSEHOLD_VULNERABILITIES_PREGNANCY = 'Pregnancy';
    public static final String HOUSEHOLD_VULNERABILITIES_CARDIOVASCULAR_CONDITION = 'Cardiovascular condition';

    public static final String AFFECTED_FACILITIES_NONE = 'None';
    public static final String AFFECTED_FACILITIES_TOILET = 'Toilet';
    public static final String AFFECTED_FACILITIES_BASIN = 'Basin';
    public static final String AFFECTED_FACILITIES_REPORTED_NO = 'No';
    public static final String AFFECTED_FACILITIES_REPORTED_YES = 'Yes';
    
    public static final String HAZARD_TYPE_EXCESS_COLD = 'Excess Cold';
    public static final String HAZARD_TYPE_DOMESTIC_HYGINE = 'Domestic Hygiene';

    public static final String CONDITION_HEATING_NOT_WORKING = 'Heating Not Working';
    public static final String SUB_TYPE_HEATING_NOT_WORKING = 'Excess Cold - Heating Not Working';

    public static final String HAZARD_SUB_TYPE_EC_HEATING_NOW_WORKING = 'Excess Cold - Heating Not Working';
    public static final String HAZARD_SUB_TYPE_DH_PESTS = 'Domestic Hygiene - Pests';

    public static final String ISSUE_NEWLY_IDENTIFIED_YES = 'Yes';
    public static final String ISSUE_NEWLY_IDENTIFIED_NO = 'No';
    public static final String PREVIOUSLY_REPORTED_YES =  'Yes';
    public static final String PREVIOUSLY_REPORTED_NO =  'No';
    public static final String HH_VULNERABILITIES_REPORTED_NONE = 'None';
    public static final String HH_VULNERABILITIES_REPORTED_ONE_OR_MORE = 'One or More';
    public static final String CUSTOMER_IMPACT_RATING_5_VERY_HIGH = '5 - Very high'; 
    public static final String CUSTOMER_IMPACT_RATING_3_MEDIUM = '3 - Medium';
    public static final String SLEEPING_ARRANGEMENT_IMPACTED_YES = 'Yes';
    public static final String ALTERNATIVE_HEATING_AVAILABLE_NO = 'No';
    public static final String KEY_AREAS_CAN_BE_HEATED_NO = 'No';

    public static final String ASSIGNED_PRIORITY_EMERGENCY = 'Emergency';
    public static final String ASSIGNED_PRIORITY_SIGNIFICANT = 'Significant';
    public static final String ASSIGNED_PRIORITY_SLIGHT = 'Slight';

    public static final String PEST_TYPES_BED_BUGS = 'Bed bugs';

    public static String HAZARD_TYPE_FIELD{
        get{
            if(HAZARD_TYPE_FIELD == null){
                HAZARD_TYPE_FIELD  = RiskAssessment__c.HazardType__c.getDescribe().getName();
            }
            return HAZARD_TYPE_FIELD;
        }
        set;
    }

    public static String HAZARD_SUB_TYPE_FIELD{
        get{
            if(HAZARD_SUB_TYPE_FIELD == null){
                HAZARD_SUB_TYPE_FIELD  = RiskAssessment__c.HazardSubType__c.getDescribe().getName();
            }
            return HAZARD_SUB_TYPE_FIELD;
        }
        set;
    }

    public static String RULE_KEY_FIELD{
        get{
            if(RULE_KEY_FIELD == null){
                RULE_KEY_FIELD  = RiskAssessment__c.RuleKey__c.getDescribe().getName();
            }
            return RULE_KEY_FIELD;
        }
        set;
    }

    public static String FIELD_SET_NAME_FIELD{
        get{
            if(FIELD_SET_NAME_FIELD == null){
                FIELD_SET_NAME_FIELD  = RiskAssessment__c.FieldSetName__c.getDescribe().getName();
            }
            return FIELD_SET_NAME_FIELD;
        }
        set;
    }

    public static String FIELDS_AND_QUESTIONS_USED_FIELD{
        get{
            if(FIELDS_AND_QUESTIONS_USED_FIELD == null){
                FIELDS_AND_QUESTIONS_USED_FIELD  = RiskAssessment__c.FieldsandQuestionsUsed__c.getDescribe().getName();
            }
            return FIELDS_AND_QUESTIONS_USED_FIELD;
        }
        set;
    }
}
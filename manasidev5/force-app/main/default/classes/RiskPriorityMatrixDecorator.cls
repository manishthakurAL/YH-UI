public with sharing class RiskPriorityMatrixDecorator {
    public static final String STATUS_ACTIVE = 'Active';
    public static final String STATUS_DRAFT = 'Draft';
    public static final String STATUS_INACTIVE = 'Inactive';

    public static final String HAZARD_TYPE_EXCESS_COLD = 'Excess Cold';
    public static final String HAZARD_TYPE_DOMESTIC_HYGINE = 'Domestic Hygiene';

    public static final String HAZARD_SUB_TYPE_EC_HEATING_NOW_WORKING = 'Excess Cold - Heating Not Working';
    public static final String HAZARD_SUB_TYPE_DH_PESTS = 'Domestic Hygiene - Pests';

    public static final String ISSUE_NEWLY_IDENTIFIED_YES = 'Yes';
    public static final String ISSUE_NEWLY_IDENTIFIED_NO = 'No';
    public static final String PREVIOUSLY_REPORTED_YES =  'Yes';
    public static final String PREVIOUSLY_REPORTED_NO = 'No';
    public static final String HH_VULNERABILITIES_REPORTED_NONE = 'None';
    public static final String HH_VULNERABILITIES_REPORTED_ONE_OR_MORE = 'One or More';
    public static final String CUSTOMER_IMPACT_RATING_5_VERY_HIGH = '5 - Very high'; 
    public static final String CUSTOMER_IMPACT_RATING_3_MEDIUM = '3 - Medium';
    public static final String SLEEPING_ARRANGEMENT_IMPACTED_YES = 'Yes';
    public static final String ALTERNATIVE_HEATING_AVAILABLE_NO = 'No';
    public static final String KEY_AREAS_CAN_BE_HEATED_NO = 'No';

    public static final String PEST_TYPES_BED_BUGS = 'Bed bugs';

    public static final String PRIORITY_TO_BE_ASSIGENED_EMERGENCY = 'Emergency';
    public static final String PRIORITY_TO_BE_ASSIGENED_SIGNIFICANT = 'Significant';
}
public with sharing class AlertDecorator {
    public static final String TYPE_PERSON = 'Person';
    public static final String TYPE_PROPERTY = 'Property';
    public static final String TYPE_TENANCY = 'Tenancy';

    public static final String CATEGORY_PROPERTY = 'Property';
    public static final String CATEGORY_ASBESTOS = 'Asbestos';
    public static final String CATEGORY_CUSTOMER = 'Customer';
    public static final String CATEGORY_DISABILITY = 'Disability';
    public static final String CATEGORY_AUTHORISATION_TYPE = 'Authorisation Type';
    public static final String CATEGORY_AWAABS_LAW_HAZARD = 'Awaab\'s Law Hazard';
    public static final String CATEGORY_CASE = 'Case';

    public static final String SUB_CATEGORY_VULNERABLE = 'Vulnerable Customer';
    public static final String SUB_CATEGORY_RIGHT_TO_BUY = 'Right to Buy or Acquire';
    public static final String SUB_CATEGORY_SECTION_20 = 'Section 20 Consultation';
    public static final String SUB_CATEGORY_POWEROFATTORNEY = 'Has Power of Attorney';
    public static final String SUB_CATEGORY_DELEGATEDAUTHORITY = 'Has Delegated Authority';
    public static final String SUB_CATEGORY_GRANTED_POWEROFATTORNEY = 'Has Granted Power of Attorney';
    public static final String SUB_CATEGORY_GRANTED_DELEGATEDAUTHORITY = 'Has Granted Delegated Authority';
    public static final String SUB_CATEGORY_PERSON_UNDER_18 = 'Person is Under 18';
    public static final String SUB_CATEGORY_DEXTERITY_ISSUES = 'Dexterity issues';
    public static final String SUB_CATEGORY_MOBILITY_ISSUES = 'Mobility issues';
    public static final String SUB_CATEGORY_AWAABS_HOUSEHOLD_VULNERABILITIES = 'Awaab\'s Law Hazard - Household Vulnerabilities';
    public static final String SUB_CATEGORY_COMPLAINT = 'Complaint';
    public static final String SUB_CATEGORY_SAFEGUARDING = 'Safeguarding';
    
    public static final String BTF_ALERT_CREATE_UPDATE_VALIDATION_FLOW_NAME = 'BTF_Alert_Create_Update_Validations_based_on_profile';
      public static String IS_ACTIVE_VALUE {
        get{
            if(IS_ACTIVE_VALUE == null){
                IS_ACTIVE_VALUE  = Alert__c.IsActiveValue__c.getDescribe().getName(); 
            }
            return IS_ACTIVE_VALUE;
        }
        private set;
    }

    public static String CATEGORY_FIELD {
        get{
            if(CATEGORY_FIELD == null){
                CATEGORY_FIELD = Alert__c.Category__c.getDescribe().getName();
            }
            return CATEGORY_FIELD;
        }
        private set;
    }

    public static String SUB_CATEGORY_FIELD {
        get{
            if(SUB_CATEGORY_FIELD == null){
                SUB_CATEGORY_FIELD = Alert__c.SubCategory__c.getDescribe().getName();
            }
             return SUB_CATEGORY_FIELD;
       }
       private set;
    }

}
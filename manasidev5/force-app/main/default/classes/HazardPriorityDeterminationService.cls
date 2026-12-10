public with sharing class HazardPriorityDeterminationService {
    private static final String NO_HELP_TEXT = '(no help text set)';
    private static final String DATE_FORMAT = 'dd/MM/yyyy HH:mm';
    private static final String NEW_LINE = '\n';
    private static final String INDENT = '   ';
    private static final String BLANK_TOKEN = '';
    private static final String SEPARATOR = '|';

    @TestVisible
    private static final String HAZARD_TYPE_LABEL = 'Hazard Type: ';
    @TestVisible
    private static final String HAZARD_SUB_TYPE_LABEL = 'Hazard Sub Type: ';
    @TestVisible
    private static final String FS_NAME_LABEL = 'Field Set Name: ';
    @TestVisible
    private static final String VERSION_NAME_LABEL = 'Version Name: ';
    @TestVisible
    private static final String CAPTURED_ON_LABEL = 'Captured On: ';
    @TestVisible
    private static final String CAPTURED_BY_LABEL = 'Captured By: ';
    @TestVisible
    private static final String FIELDS_USED_LABEL ='Fields Used: ';
    @TestVisible
    private static final String FIELD_API_NAME_LABEL = '. Field API Name: ';
    @TestVisible
    private static final String FIELD_LABEL = 'Field Label: ';
    @TestVisible
    private static final String QUESTION_ASKED_LABEL = 'Question Asked: ';

    private SObject record;
    private String hazardType;
    private String hazardSubType;
    private Boolean captureHelpText;
    private String fieldSetName;
    private String versionName; 

    private List<RiskAssessment__c> records;
    private List<String> hazardTypeList;
    private List<String> hazardSubTypeList;

    public HazardPriorityDeterminationService(SObject record) {
        this.record = record;
        this.hazardType = (String)record.get(RiskAssessmentDecorator.HAZARD_TYPE_FIELD);
        this.hazardSubType = (String)record.get(RiskAssessmentDecorator.HAZARD_SUB_TYPE_FIELD);
        this.captureHelpText = record.getSObjectType() == RiskAssessment__c.getSObjectType() ? true : false;

        AwaabsHazardToFieldSetMappingService awaabsHazardToFSMappingSvc =  
                new AwaabsHazardToFieldSetMappingService(this.hazardSubType);
        this.fieldSetName = awaabsHazardToFSMappingSvc.getFieldSetApiName();
        this.versionName = awaabsHazardToFSMappingSvc.getVersionName(); 
    }

    public HazardPriorityDeterminationService(List<RiskAssessment__c> records) {
        this.records = records;
        this.hazardTypeList = new List<String>();
        this.hazardSubTypeList = new List<String>();
        for(SObject rec : this.records){
            this.hazardTypeList.add((String)rec.get(RiskAssessmentDecorator.HAZARD_TYPE_FIELD));
            this.hazardSubTypeList.add((String)rec.get(RiskAssessmentDecorator.HAZARD_SUB_TYPE_FIELD));
        }
    }
    
    private Map<String, RiskPriorityMatrix__c> riskPriorityMatrixByKey{
        get{
            if(this.riskPriorityMatrixByKey == null){
                this.riskPriorityMatrixByKey = new Map<String, RiskPriorityMatrix__c>();
                if(!this.hazardTypeList.isEmpty() && !this.hazardSubTypeList.isEmpty()){
                    for(RiskPriorityMatrix__c rpmRec : [SELECT Id, Name, HazardType__c, HazardSubType__c,
                                RuleKey__c, FieldSetName__c, PriorityToBeAssigned__c, Status__c
                                FROM RiskPriorityMatrix__c
                                WHERE Status__c = :RiskPriorityMatrixDecorator.STATUS_ACTIVE AND
                                    HazardType__c IN :this.hazardTypeList AND
                                    HazardSubType__c IN :this.hazardSubTypeList
                                WITH SYSTEM_MODE
                                ORDER BY CreatedDate ASC]) {
                        riskPriorityMatrixByKey.put(getRiskPriorityMatrixKey(rpmRec), rpmRec);
                    }
                }
            }
            return this.riskPriorityMatrixByKey;
        }
        set;
    }

    private String getRiskPriorityMatrixKey(SObject record){
        return (String)record.get(RiskAssessmentDecorator.HAZARD_TYPE_FIELD) + '_' +
            (String)record.get(RiskAssessmentDecorator.HAZARD_SUB_TYPE_FIELD) + '_' +
            (String)record.get(RiskAssessmentDecorator.FIELD_SET_NAME_FIELD) + '_' +
            (String)record.get(RiskAssessmentDecorator.RULE_KEY_FIELD);
    }

    private static Map<String, Schema.FieldSet> riskAssessmentFieldSets{
        get{
            if(riskAssessmentFieldSets == null){
                riskAssessmentFieldSets = RiskAssessment__c.SObjectType.getDescribe().fieldSets.getMap();
            }
            return riskAssessmentFieldSets;
        }
        set;
    } 

    @TestVisible
    private static Map<String, List<Schema.DescribeFieldResult>> fieldInfoListByHazardSubType = new Map<String, List<Schema.DescribeFieldResult>>();

    private List<Schema.DescribeFieldResult> fieldInfoList{
        get{
            if(this.fieldInfoList == null){
                this.fieldInfoList = fieldInfoListByHazardSubType.get(this.hazardSubType);
                if(this.fieldInfoList == null){
                    this.fieldInfoList = new List<Schema.DescribeFieldResult>();
                    if(riskAssessmentFieldSets.containsKey(this.fieldSetName)){
                        for (Schema.FieldSetMember member : 
                                        riskAssessmentFieldSets.get(this.fieldSetName).getFields()) {
                            this.fieldInfoList.add(member.getSObjectField().getDescribe());
                        }
                    }
                    fieldInfoListByHazardSubType.put(this.hazardSubType, this.fieldInfoList);
                }
            }
            return this.fieldInfoList;
        }
        set;
    }
    
    private String fieldsUsedForPrioritySnapshot{
        get{
            if(this.fieldsUsedForPrioritySnapshot == null){
                List<String> lines = new List<String>();
                lines.add(HAZARD_TYPE_LABEL + valueOrDash(this.hazardType));
                lines.add(HAZARD_SUB_TYPE_LABEL + valueOrDash(this.hazardSubType));
                lines.add(FS_NAME_LABEL + valueOrDash(this.fieldSetName));
                lines.add(VERSION_NAME_LABEL + valueOrDash(this.versionName));
                lines.add(CAPTURED_ON_LABEL + Datetime.now().format(DATE_FORMAT));
                lines.add(CAPTURED_BY_LABEL + UserInfo.getName() + ' (Id: '+ UserInfo.getUserId() +')');
                lines.add(FIELDS_USED_LABEL + this.fieldInfoList.size());
                lines.add('');
                
                Integer count = 1;
                for (Schema.DescribeFieldResult field : this.fieldInfoList) {
                    lines.add('');
                    lines.add(count + FIELD_API_NAME_LABEL + field.getName());
                    lines.add(INDENT + FIELD_LABEL + valueOrDash(field.getLabel()));
                    if(this.captureHelpText){
                        lines.add(INDENT + QUESTION_ASKED_LABEL + cleanHelpText(field.getInlineHelpText()));
                    }
                    ++count;
                }
                this.fieldsUsedForPrioritySnapshot = String.join(lines, NEW_LINE);
            }
            return this.fieldsUsedForPrioritySnapshot;
        }
        private set;
    }

    private String ruleKey{
        get{
            if(String.isBlank(this.ruleKey)){
                List<String> parts = new List<String>();
                for(Schema.DescribeFieldResult field : this.fieldInfoList){
                    parts.add(normaliseValue(record.get(field.getName()), field.getType()));
                }
                this.ruleKey = String.join(parts, SEPARATOR);
            }
            return this.ruleKey;
        }
        private set;
    }

    public void populateRuleKeyAndFildsUsedForPriority(){
        record.put(RiskAssessmentDecorator.FIELD_SET_NAME_FIELD, this.fieldSetName);
        record.put(RiskAssessmentDecorator.RULE_KEY_FIELD, this.ruleKey);
        record.put(RiskAssessmentDecorator.FIELDS_AND_QUESTIONS_USED_FIELD, this.fieldsUsedForPrioritySnapshot);
    }

    public void determineAndAssignPriority(){
        for(RiskAssessment__c raRec : this.records){
            String key = getRiskPriorityMatrixKey(raRec);
            RiskPriorityMatrix__c rpmRec = this.riskPriorityMatrixByKey.get(key);
            raRec.MatchedRiskPriorityMatrixRecord__c = rpmRec?.Name;
            raRec.AssignedPriority__c = rpmRec?.PriorityToBeAssigned__c;
        }
    }

    private static String valueOrDash(String value) {
        return String.isBlank(value) ? '-' : value;
    }

    private static String cleanHelpText(String helpText) {
        if (String.isBlank(helpText)) {
            return NO_HELP_TEXT;
        }
        return helpText.replaceAll('\\s*[\\r\\n]+\\s*', ' ').trim();
    }

    private static String normaliseValue(Object value, Schema.DisplayType fieldType) {
        String text;
        if (value == null) {
            text = BLANK_TOKEN;
        } else{
            if (fieldType == Schema.DisplayType.BOOLEAN) {
                text = String.valueOf((Boolean) value);
            } else if (value instanceof Decimal) {
                text = ((Decimal) value).stripTrailingZeros().toPlainString();
            } else if (value instanceof Integer || value instanceof Long || value instanceof Double) {
                text = Decimal.valueOf(String.valueOf(value)).stripTrailingZeros().toPlainString();
            } else {
                text = String.valueOf(value);
            }
        }
        text = text.trim().toLowerCase().replace(SEPARATOR, '\\' + SEPARATOR);
        return text;
    }
}
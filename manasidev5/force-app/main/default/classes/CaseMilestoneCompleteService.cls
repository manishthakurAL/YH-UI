public without sharing class CaseMilestoneCompleteService {

    private static final Map<String, Map<String, String>> MILESTONE_FIELD_BY_NAME_BY_RECORDTYPENAME = new Map<String, Map<String, String>>{
        CaseDecorator.RECORD_TYPE_AWAABSLAW_HAZARD => new Map<String, String>{
            CaseMilestoneDecorator.CASE_MILESTONE_EMERGENCY_WORK => CaseDecorator.CASE_DATETIME_EMERGENCY_WORK_STARTED,
            CaseMilestoneDecorator.CASE_MILESTONE_INVESTIGATE_AND_IDENTIFY => CaseDecorator.CASE_DATETIME_INSPECTION_COMPLETED,
            CaseMilestoneDecorator.CASE_MILESTONE_EMERGENCY_INVESTIGATION => CaseDecorator.CASE_DATETIME_INSPECTION_COMPLETED,
            CaseMilestoneDecorator.CASE_MILESTONE_BEGIN_FURTHER_WORKS => CaseDecorator.CASE_DATE_REPAIR_BOOKED_WITH_CUSTOMER,
            CaseMilestoneDecorator.CASE_MILESTONE_CUSTOMER_REPORT => CaseDecorator.CASE_DATE_REPORT_SENT_TO_CUSTOMER,
            CaseMilestoneDecorator.CASE_MILESTONE_SAFETY_WORKS => CaseDecorator.CASE_DATE_SAFETY_WORKS_COMPLETED,
            CaseMilestoneDecorator.CASE_MILESTONE_START_FURTHER_WORKS => CaseDecorator.CASE_DATE_RELEVANT_WORK_OR_REPAIR_BEGAN
        }
    };

    private List<Id> caseIds;

    private List<CaseMilestone> existingMilestones{
        get{
            if (this.existingMilestones == null) {
                this.existingMilestones = new List<CaseMilestone>();
                if (!this.caseIds.isEmpty()) {
                    this.existingMilestones = [SELECT Id, CaseId, MilestoneType.Name, CompletionDate, Case.RecordType.DeveloperName,
                                                    Case.DateandTimeEmergencyWorkStarted__c, Case.DatetimeInspectionCompleted__c,
                                                    Case.DateRepairBookedWithCustomer__c, Case.DateReportSentToCustomer__c,
                                                    Case.DateSafetyWorksCompleted__c, Case.DateRelevantWorkorRepairBegan__c
                                                    FROM CaseMilestone
                                                    WHERE CaseId IN :this.caseIds];
                }
            }
            return this.existingMilestones;
        }
        set;
    }

    public CaseMilestoneCompleteService (List<Id> caseIds){
        this.caseIds = caseIds;
    }

    public void execute(){
        List<CaseMilestone> milestonesToUpdate = new List<CaseMilestone>();
        for (CaseMilestone milestone : this.existingMilestones) {
            String recordTypeName = milestone.Case.RecordType.DeveloperName;
            String milestoneName = milestone.MilestoneType.Name;

            if (MILESTONE_FIELD_BY_NAME_BY_RECORDTYPENAME.containsKey(recordTypeName) &&
                MILESTONE_FIELD_BY_NAME_BY_RECORDTYPENAME.get(recordTypeName).containsKey(milestoneName)) {

                String fieldName = MILESTONE_FIELD_BY_NAME_BY_RECORDTYPENAME.get(recordTypeName).get(milestoneName);
                Datetime completionDate = (Datetime) milestone.Case.get(fieldName);

                if (milestone.CompletionDate != completionDate) {
                    milestonesToUpdate.add(new CaseMilestone(
                        Id = milestone.Id,
                        CompletionDate = completionDate
                    ));
                }
            }
        }
        if (!milestonesToUpdate.isEmpty()) {
            update milestonesToUpdate;
        }
    }

    public without sharing class CaseMilestoneCompleteQueueable implements Queueable{ 
        private List<Id> caseIds;

        public CaseMilestoneCompleteQueueable(List<Id> caseIds){
            this.caseIds = caseIds;
        }

        public void execute(QueueableContext context){
            new CaseMilestoneCompleteService(caseIds).execute();
        }
    }
}
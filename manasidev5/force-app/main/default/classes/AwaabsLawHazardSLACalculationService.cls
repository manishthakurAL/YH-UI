public with sharing class AwaabsLawHazardSLACalculationService {
    private DateTime startDateTime;
    private List<Case> casesList;
    private Map<Id, Case> oldCasesMap;
    private static final Set<String> MILESTONE_TYPES_TO_REMOVE = new Set<String>{
                                        CaseMilestoneDecorator.CASE_MILESTONE_CUSTOMER_REPORT, 
                                        CaseMilestoneDecorator.CASE_MILESTONE_SAFETY_WORKS, 
                                        CaseMilestoneDecorator.CASE_MILESTONE_BEGIN_FURTHER_WORKS, 
                                        CaseMilestoneDecorator.CASE_MILESTONE_START_FURTHER_WORKS, 
                                        CaseMilestoneDecorator.CASE_MILESTONE_CUSTOMER_CONTACT
                                    };

    private Set<Id> milestoneToRemoveCaseIds = new Set<Id>();

    private Map<Id, List<Id>> milestoneByCaseIdMap{
        get{
            if(this.milestoneByCaseIdMap == null && !this.milestoneToRemoveCaseIds.isEmpty()){
                this.milestoneByCaseIdMap = new Map<Id, List<Id>>();
                for(CaseMilestone cm : [SELECT Id, CaseId, StartDate 
                        FROM CaseMilestone
                        WHERE caseId IN: milestoneToRemoveCaseIds AND 
                              MilestoneType.Name IN: MILESTONE_TYPES_TO_REMOVE AND 
                              IsCompleted = FALSE ORDER BY CreatedDate DESC]){
                    if(!this.milestoneByCaseIdMap.containsKey(cm.CaseId)){
                        this.milestoneByCaseIdMap.put(cm.CaseId, new List<Id>{cm.Id});
                    } else {
                        this.milestoneByCaseIdMap.get(cm.CaseId).add(cm.Id);
                    }
                }
            }
            return this.milestoneByCaseIdMap;
        }
        set;
    }

    public AwaabsLawHazardSLACalculationService(){
        this.startDateTime = System.now();
    }

    @TestVisible
    private AwaabsLawHazardSLACalculationService(DateTime startDateTime){
        this.startDateTime = startDateTime;
    }

    public void calculateSLADates(List<Case> casesList, Map<Id, Case> oldCasesMap) {
        BusinessHourService businessHourService = new BusinessHourService(BusinessHourDecorator.DEFAULT_BUSINESS_HOUR);
        this.casesList = casesList;
        this.oldCasesMap = oldCasesMap;

        for (Case caseRecord : this.casesList) {
            if (caseRecord.RecordTypeId == CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD &&
                    (caseRecord.Priority == CaseDecorator.PRIORITY_SIGNIFICANT || caseRecord.Priority == CaseDecorator.PRIORITY_EMERGENCY)) {
                Case oldCaseRecord = (this.oldCasesMap != null) ? this.oldCasesMap.get(caseRecord.Id) : null;
                Boolean isNewOrUpdated = (oldCaseRecord == null || caseRecord.Priority != oldCaseRecord.Priority);

                if (caseRecord.OriginalReceivedDateTime__c != null &&
                        (isNewOrUpdated ||
                         caseRecord.OriginalReceivedDateTime__c != oldCaseRecord.OriginalReceivedDateTime__c)) {
                    caseRecord.SLAStartDate__c = caseRecord.OriginalReceivedDateTime__c;
                }

                if(oldCaseRecord != null && caseRecord.DatetimeInspectionCompleted__c != oldCaseRecord.DatetimeInspectionCompleted__c){
                    this.milestoneToRemoveCaseIds.add(caseRecord.Id);
                }

                if (caseRecord.DatetimeInspectionCompleted__c != null &&
                        (isNewOrUpdated ||
                         caseRecord.DatetimeInspectionCompleted__c != oldCaseRecord.DatetimeInspectionCompleted__c ||
                         (caseRecord.FurtherWorksRequired__c != oldCaseRecord.FurtherWorksRequired__c &&
                          caseRecord.FurtherWorksRequired__c == CaseDecorator.YES))) {
                    caseRecord.SLAStartDate__c = caseRecord.DatetimeInspectionCompleted__c;
                }

                if (oldCasesMap != null && caseRecord.CompletedMilestones__c != oldCasesMap.get(caseRecord.Id).CompletedMilestones__c 
                        && caseRecord.CompletedMilestones__c == CaseMilestoneDecorator.CASE_MILESTONE_CUSTOMER_CONTACT){  
                    caseRecord.SLAStartDate__c = businessHourService.getNextBusinessDay(System.now(),null);
                }
            }
        }
        if(!this.milestoneToRemoveCaseIds.isEmpty()){
            this.removeMilestonesForRecalculation();
        }
    }
    
    public void removeMilestonesForRecalculation(){
        for(Case caseRecord : this.casesList){
            if(this.milestoneByCaseIdMap != null && this.milestoneByCaseIdMap.containsKey(caseRecord.Id)){
                List<String> msIdsToRemove = this.milestoneByCaseIdMap.get(caseRecord.Id);
                this.removeCaseMilestoneIdsFromMSFields(caseRecord, msIdsToRemove);
            }
        }
    }    

    private void removeCaseMilestoneIdsFromMSFields(Case caseRecord, List<String> msIdsToRemove){
        if(String.isNotBlank(caseRecord.MSIdsStartDateSynched__c)){
            caseRecord.MSIdsStartDateSynched__c = this.parseStringRemoveIds(caseRecord.MSIdsStartDateSynched__c, msIdsToRemove);
        }
        if(String.isNotBlank(caseRecord.MSIdsDurationCalculated__c)){
            caseRecord.MSIdsDurationCalculated__c = this.parseStringRemoveIds(caseRecord.MSIdsDurationCalculated__c, msIdsToRemove);
        }
    }

    private String parseStringRemoveIds(String stringToParse, List<String> msIdsToRemove){
        List<String> idList = new List<String>();
        for(String item : stringToParse.split(';')){
            if(!msIdsToRemove.contains(item)){
                idList.add(item);
            }
        }
        return String.join(idList, ';');
    }
}
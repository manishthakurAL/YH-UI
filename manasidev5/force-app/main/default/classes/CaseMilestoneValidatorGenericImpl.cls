public with sharing class CaseMilestoneValidatorGenericImpl implements ICaseMilestoneValidator {

    private List<Case> newCases;

    private Set<Id> caseIds {
        get {
            if(this.caseIds == null){
                this.caseIds = new Map<Id, Case>(this.newCases).keySet();
            }
            return this.caseIds;
        }
        set;
    }

    private Map<String, List<CaseMilestoneValidatorDetail__mdt>> milestoneValidators{
        get{
            if(this.milestoneValidators == null){
                this.milestoneValidators = new Map<String, List<CaseMilestoneValidatorDetail__mdt>>();
                for(CaseMilestoneValidatorDetail__mdt vRec : [SELECT Id, CaseMilestoneValidator__r.DeveloperName,CaseType__c,MilestoneName__c,RequiredFieldAPIName__c,Stage__c FROM CaseMilestoneValidatorDetail__mdt]){
                    if(!this.milestoneValidators.containsKey(vRec.CaseMilestoneValidator__r.DeveloperName)){
                        this.milestoneValidators.put(vRec.CaseMilestoneValidator__r.DeveloperName, new List<CaseMilestoneValidatorDetail__mdt>());
                    }
                    this.milestoneValidators.get(vRec.CaseMilestoneValidator__r.DeveloperName).add(vRec);
                }
            }
            return this.milestoneValidators;
        }
        set;
    }

    @testVisible
    private Map<Id, List<CaseMilestone>> caseMilestonesByCaseId{
        get{
            if(this.caseMilestonesByCaseId == null){
                this.caseMilestonesByCaseId = new Map<Id, List<CaseMilestone>>();
                for(CaseMilestone milestone : [SELECT Id, CaseId, MilestoneType.Name, IsViolated FROM CaseMilestone WHERE CaseId IN : this.caseIds AND IsViolated = true]){
                    if(!this.caseMilestonesByCaseId.containsKey(milestone.CaseId)){
                        this.caseMilestonesByCaseId.put(milestone.CaseId, new List<CaseMilestone>());
                    }
                    this.caseMilestonesByCaseId.get(milestone.CaseId).add(milestone);
                }
            }
            return this.caseMilestonesByCaseId;
        }
        set;
    }

    public CaseMilestoneValidatorGenericImpl(List<Case> newCases){
        this.newCases = newCases;
    }

    public void validateMilestones() {
        for(Case newCase : this.newCases){
            List<CaseMilestone> violatedMilestones = new List<CaseMilestone>(this.caseMilestonesByCaseId.get(newCase.Id));
            
            for(CaseMilestone milestone : violatedMilestones){
                checkRequiredFieldPopulatedOnViolation(newCase, milestone);
            }
        }
    }

    private void checkRequiredFieldPopulatedOnViolation(Case caseRecord, CaseMilestone milestone){
        String caseRecordTypeName = CaseDecorator.CASE_RECORDTYPE_NAME_BY_ID.get(caseRecord.RecordTypeId);
        List<CaseMilestoneValidatorDetail__mdt> validators = this.milestoneValidators.get(caseRecordTypeName);
        for(CaseMilestoneValidatorDetail__mdt vRec : validators){
            if(String.IsBlank(vRec.CaseType__c) || vRec.CaseType__c == caseRecord.CaseType__c){
                if(vRec.MilestoneName__c == milestone.MilestoneType.Name && 
                            vRec.Stage__c == caseRecord.Status && 
                            (caseRecord.get(vRec.RequiredFieldAPIName__c) == null || 
                                String.isBlank(String.valueOf(caseRecord.get(vRec.RequiredFieldAPIName__c))))){
                    caseRecord.addError(milestone.MilestoneType.Name + ' Milestone is violated : The ' + vRec.RequiredFieldAPIName__c + ' field is required to move stage to ' + caseRecord.Status);
                }
            }
        }
    }
    
}
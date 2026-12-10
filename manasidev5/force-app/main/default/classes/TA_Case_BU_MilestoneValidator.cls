public without sharing class TA_Case_BU_MilestoneValidator implements TriggerAction.BeforeUpdate{
    
    public void beforeUpdate(List<Case> newList, List<Case> oldList){

        List<Case> casesToValidate = new List<Case>();
        
        Map<Id, Case> oldCasesMap = new Map<Id, Case>(oldList);
        for(Case caseRecord : newList) {
            if(CaseDecorator.CASE_RECORD_TYPES_TO_VALIDATE_MILESTONES.contains(caseRecord.RecordTypeId)){
                casesToValidate.add(caseRecord);
            }
        }

        if(!casesToValidate.isEmpty()){
            new CaseMilestoneValidatorService(casesToValidate).validate();
        }

    }
}
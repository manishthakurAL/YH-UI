public without sharing class TA_Case_BIU_BreachASBSetCategory implements TriggerAction.BeforeUpdate, TriggerAction.BeforeInsert {

    public void beforeInsert(List<Case> newList){
        List<Case> newCaseList = new List<Case>();
        Id breachAsbRecordTypeId = CaseDecorator.RECORD_TYPE_ID_BREACH_ASB;
        for (Case cRec : newList) {
            if (cRec.RecordTypeId == breachAsbRecordTypeId) {
                newCaseList.add(cRec);
            }
        }
        if (!newCaseList.isEmpty()) {
            new CaseBreachASBCategoryMappingService(newList).execute();
        }
    }

    public void beforeUpdate(List<Case> newList, List<Case> oldList){
        List<Case> updateCaseList = new List<Case>();
        Map<Id, Case> oldCaseMap = new Map<Id, Case>(oldList);
        Id breachAsbRecordTypeId = CaseDecorator.RECORD_TYPE_ID_BREACH_ASB;
        for (Case cRec : newList) {
            if (cRec.recordTypeId == breachAsbRecordTypeId && cRec.Issue__c != oldCaseMap.get(cRec.Id).Issue__c) {
                updateCaseList.add(cRec);
            }
        }

        if (!updateCaseList.isEmpty()) {
            new CaseBreachASBCategoryMappingService(updateCaseList).execute();
        }
    }
}
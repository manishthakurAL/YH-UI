public without sharing class TA_Case_BU_AwaabsHazardAutomation implements TriggerAction.BeforeUpdate{
    List<Case> caseList = new List<Case>();

    public void beforeUpdate(List<Case> newList, List<Case> oldList){
        Map<Id, Case> oldCaseMap = new Map<Id, Case>(oldList);
        for(Case cRec : newList){
            if(cRec.recordTypeId == CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD && 
                    oldCaseMap.get(cRec.Id).Status == cRec.Status && 
                    cRec.Status == CaseDecorator.STATUS_NEW){
                caseList.add(cRec);
            }
        }

        if(!caseList.isEmpty()){
            new AwaabsHazardAutomationService(caseList).process();
        }
    }
    
}
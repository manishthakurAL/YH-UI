public with sharing class TA_RiskPriorityMatrix_BU_OnActivation implements TriggerAction.BeforeUpdate {
    public void beforeUpdate(List<RiskPriorityMatrix__c> newList, List<RiskPriorityMatrix__c> oldList){
        Map<Id, RiskPriorityMatrix__c> oldMap = new Map<Id, RiskPriorityMatrix__c>(oldList);
        for(RiskPriorityMatrix__c newRec : newList){
            RiskPriorityMatrix__c oldRec = oldMap.get(newRec.Id);
            if(newRec.Status__c == RiskPriorityMatrixDecorator.STATUS_ACTIVE && 
                    oldRec.Status__c == RiskPriorityMatrixDecorator.STATUS_DRAFT){
                new HazardPriorityDeterminationService(newRec).populateRuleKeyAndFildsUsedForPriority();
                newRec.ActivationStartDate__c = Date.Today();
                newRec.ActivatedBy__c = UserInfo.getUserId();
            } else if(newRec.Status__c == RiskPriorityMatrixDecorator.STATUS_INACTIVE && 
                    oldRec.Status__c == RiskPriorityMatrixDecorator.STATUS_ACTIVE){
                newRec.ActivationEndDate__c = Date.Today();
                newRec.DeactivatedBy__c = UserInfo.getUserId();
            }
        }
    }
}
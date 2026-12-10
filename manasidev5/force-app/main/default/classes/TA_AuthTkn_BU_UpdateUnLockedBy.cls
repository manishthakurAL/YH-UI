public with sharing class TA_AuthTkn_BU_UpdateUnLockedBy implements TriggerAction.BeforeUpdate{

    public void beforeUpdate(List<AuthenticationToken__c> newList,List<AuthenticationToken__c> oldList) {
        Map<Id, AuthenticationToken__c> oldMap = new Map<Id, AuthenticationToken__c>(oldList);

        for (AuthenticationToken__c authTk : newList) {
            AuthenticationToken__c oldAuthTk = oldMap.get(authTk.Id);
            if ((oldAuthTk.Status__c == AuthenticationTokenDecorator.STATUS_LOCKED && authTk.Status__c == AuthenticationTokenDecorator.STATUS_UNLOCK)) {
                authTk.UnlockedBy__c = UserInfo.getUserId();
            }
        }
    }
}
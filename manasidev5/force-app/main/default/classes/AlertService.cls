public with sharing class AlertService {
    private Alert__c alert;
    public AlertService(Alert__c alert){
        this.alert = alert;
    }

    public boolean canSynchWithOrchard(){
        return this.alert.Type__c == AlertDecorator.TYPE_TENANCY &&this.alert.Category__c == AlertDecorator.CATEGORY_AWAABS_LAW_HAZARD && this.alert.SubCategory__c == AlertDecorator.SUB_CATEGORY_AWAABS_HOUSEHOLD_VULNERABILITIES;
    }
}
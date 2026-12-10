public without sharing class TA_ServiceAppointment_BIU_ClearSync implements TriggerAction.BeforeUpdate, TriggerAction.BeforeInsert {
    
    public static void beforeInsert(List<ServiceAppointment> newList) {
        for(ServiceAppointment saRec : newList){
            if(saRec.LastSynchDirection__c != null){
                saRec.LastSynchDirection__c = null;
            }
        }
    }

    public static void beforeUpdate(List<ServiceAppointment> newList, List<ServiceAppointment> oldList) {
        for(ServiceAppointment saRec : newList){
            if(saRec.LastSynchDirection__c != null){
                saRec.LastSynchDirection__c = null;
            }
        }
    }
}
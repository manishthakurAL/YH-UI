public without sharing class TA_ServiceAppointment_BU_SetIntStatus implements TriggerAction.BeforeUpdate {
    
    public static void beforeUpdate(List<ServiceAppointment> newList, List<ServiceAppointment> oldList) {
        Map<Id, ServiceAppointment> oldMap = new Map<Id, ServiceAppointment>(oldList);
        for(ServiceAppointment saRec : newList){
            if(saRec.Status == oldMap.get(saRec.Id).Status &&  
                    saRec.OrchardAppointmentId__c != null &&                   
                    saRec.IntegrationStatus__c == ServiceAppointmentDecorator.INT_STATUS_SYNCED && 
                    (oldMap.get(saRec.Id).IntegrationStatus__c == ServiceAppointmentDecorator.INT_STATUS_NEW || 
                        oldMap.get(saRec.Id).IntegrationStatus__c == ServiceAppointmentDecorator.INT_STATUS_AMEND) && 
                    saRec.LastSynchDirection__c == ServiceAppointmentDecorator.SYNC_FROM_SALESFORCE_TO_EXTERNAL){
                if(saRec.StatusCategory == ServiceAppointmentDecorator.STATUS_CAT_CANNOT_COMPLETE){
                    saRec.IntegrationStatus__c = ServiceAppointmentDecorator.INT_STATUS_FAIL;
                } else if(saRec.StatusCategory == ServiceAppointmentDecorator.STATUS_CAT_COMPLETED){
                    saRec.IntegrationStatus__c = ServiceAppointmentDecorator.INT_STATUS_COMPLETE;
                } else if(saRec.StatusCategory == ServiceAppointmentDecorator.STATUS_CAT_CANCELED){
                    saRec.IntegrationStatus__c = ServiceAppointmentDecorator.INT_STATUS_CANCEL;
                }
            }
        }
    }
    
}
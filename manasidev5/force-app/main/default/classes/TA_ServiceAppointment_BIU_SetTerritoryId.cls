public without sharing class TA_ServiceAppointment_BIU_SetTerritoryId implements TriggerAction.BeforeUpdate, TriggerAction.BeforeInsert {
    
    public static void beforeInsert(List<ServiceAppointment> newList) {        
        List<ServiceAppointment> saList = new List<ServiceAppointment>();
        for(ServiceAppointment saRec : newList){
            if(saRec.ParentTerritoryId__c == null){
                saList.add(saRec);
            }
        }
        if(!saList.isEmpty()){
            new PopulateServiceTerritoryInSAService(saList).populate();            
        }
    }

    public static void beforeUpdate(List<ServiceAppointment> newList, List<ServiceAppointment> oldList) {
        List<ServiceAppointment> saList = new List<ServiceAppointment>();
        Map<Id, ServiceAppointment> oldMap = new Map<Id, ServiceAppointment>(oldList);
        for(ServiceAppointment saRec : newList){
            if((saRec.ParentTerritoryId__c == null || saRec.ParentTerritoryId__c != saRec.ServiceTerritoryId) && 
                    saRec.StatusCategory == ServiceAppointmentDecorator.STATUS_NONE && 
                    oldMap.get(saRec.Id).StatusCategory != ServiceAppointmentDecorator.STATUS_NONE){
                saList.add(saRec);
            }
        }
        
        if(!saList.isEmpty()){
            new PopulateServiceTerritoryInSAService(saList).populate();
        }
    }
    
}
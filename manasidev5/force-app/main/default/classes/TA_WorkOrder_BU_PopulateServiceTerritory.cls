public without sharing class TA_WorkOrder_BU_PopulateServiceTerritory  implements TriggerAction.beforeUpdate{

    public void beforeUpdate(List<WorkOrder> newList, List<WorkOrder> oldList){
        List<WorkOrder> woList = new List<WorkOrder>();
        Map<Id, WorkOrder> oldMap = new Map<Id, WorkOrder>(oldList);        
        for(WorkOrder woRec : newList){
            if(woRec.Latitude != oldMap.get(woRec.Id).Latitude || 
                        woRec.Longitude != oldMap.get(woRec.Id).Longitude ||
                        woRec.WorkTypeId != oldMap.get(woRec.Id).WorkTypeId){
                woList.add(woRec);
            }
        }

        if(!woList.isEmpty()){
            new PopulateServiceTerritoryInWOService(woList).populate();
        }
    }  

}
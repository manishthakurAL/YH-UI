public without sharing class PopulateServiceTerritoryInWOService {

    private List<WorkOrder> woList;

    private Map<Id, Id> serviceTerritoryIdByWoId{
        get{
            if(this.serviceTerritoryIdByWoId == null){
                this.serviceTerritoryIdByWoId = new WorkOrderServiceTerritoryMapService(this.woList).serviceTerritoryIdByWoId;
            }
            return this.serviceTerritoryIdByWoId;
        }
        set;
    }

    public PopulateServiceTerritoryInWOService(List<WorkOrder> woList) {
        this.woList = new List<WorkOrder>(woList);
    }

    public void populate(){        
        for(WorkOrder woRec : this.woList){
            if(woRec.WorkTypeId == null || woRec.longitude == null || woRec.latitude == null){
                woRec.ServiceTerritoryId = null;
            }else{
                if(this.serviceTerritoryIdByWoId.containsKey(woRec.Id)){
                    woRec.ServiceTerritoryId = this.serviceTerritoryIdByWoId.get(woRec.Id);
                }else{
                    woRec.ServiceTerritoryId = null;
                }
            }
        }      
    }

}
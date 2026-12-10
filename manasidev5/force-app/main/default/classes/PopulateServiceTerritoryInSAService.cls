public without sharing class PopulateServiceTerritoryInSAService {

    public List<ServiceAppointment> saList{
        public get;
        private set;
    }

    private List<Id> woIdList{
        get{
            if(this.woIdList == null){
                this.woIdList = new List<Id>();
                for(ServiceAppointment saRec : this.saList){
                    if(saRec.ParentRecordId != null && saRec.ParentRecordId.getSObjectType() == WorkOrder.SObjectType){
                        this.woIdList.add(saRec.ParentRecordId);
                    }
                }
            }
            return this.woIdList;
        }
        set;
    }

    private Map<Id, WorkOrder> woMap{
        get{
            if(this.woMap == null && !this.woIdList.isEmpty()){
                this.woMap = new Map<Id, Workorder>();
                for(WorkOrder woRec : [SELECT Id, WorkTypeId, WorkType.TerritoryGroup__c, longitude, latitude FROM WorkOrder WHERE Id IN : this.woIdList WITH SYSTEM_MODE]){
                    this.woMap.put(woRec.Id, woRec);
                }
            }
            return this.woMap;
        }
        set;
    }

    private Map<Id, Id> serviceTerritoryIdByWoId{
        get{
            if(this.serviceTerritoryIdByWoId == null){
                this.serviceTerritoryIdByWoId = new WorkOrderServiceTerritoryMapService(this.woMap.values(), this.woMap).serviceTerritoryIdByWoId;
            }
            return this.serviceTerritoryIdByWoId;
        }
        set;
    }

    public PopulateServiceTerritoryInSAService(List<ServiceAppointment> saList) {
        this.saList = new List<ServiceAppointment>(saList);
    }
    
    public void populate(){        
        for(ServiceAppointment saRec : this.saList){
            if(this.serviceTerritoryIdByWoId.containsKey(saRec.ParentRecordId)){
                saRec.ServiceTerritoryId = this.serviceTerritoryIdByWoId.get(saRec.ParentRecordId);
            }else{
                saRec.ServiceTerritoryId = null;
            }
        }      
    }
}
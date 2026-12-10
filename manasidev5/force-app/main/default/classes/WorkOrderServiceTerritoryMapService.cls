public without sharing class WorkOrderServiceTerritoryMapService {
    
    private List<WorkOrder> woList;
    
    private Map<Id, WorkOrder> woMap{
        get{
            if(this.woMap == null && !this.woList.isEmpty()){
                this.woMap = new Map<Id, Workorder>();
                for(WorkOrder woRec : [SELECT Id,WorkTypeId, WorkType.TerritoryGroup__c FROM WorkOrder WHERE Id =: this.woList WITH SYSTEM_MODE]){
                    woMap.put(woRec.Id, woRec);
                }
            }
            return this.woMap;
        }
        set;
    }

    private Map<Id, List<Id>> polygonsIdByWoId{
        get{
            if(this.polygonsIdByWoId == null){
                this.polygonsIdByWoId = new Map<Id, List<Id>>();
                for(WorkOrder woRec : this.woList){
                    if(woRec.longitude != null && woRec.latitude != null){
                        Map<Id, FSL__Polygon__c> polygons = new Map<Id, FSL__Polygon__c>(
                                    FSL.PolygonUtils.getAllPolygonsByLatLong(
                                        double.valueOf(woRec.longitude),
                                        double.valueOf(woRec.latitude)
                                    )
                        );
                        if(!polygons.isEmpty()){
                            this.polygonsIdByWoId.put(woRec.Id, new List<Id>(polygons.keySet()));
                        }else{
                            this.polygonsIdByWoId.put(woRec.Id, new List<Id>());
                        }
                    }
                }
            }
            return this.polygonsIdByWoId;
        }
        set;
    }

    private List<Id> allPolygonsId{
        get{
            if(this.allPolygonsId == null){
                this.allPolygonsId = new List<Id>();
                for(List<Id> idList : this.polygonsIdByWoId.values()){
                    this.allPolygonsId.addAll(idList);
                }
            }
            return this.allPolygonsId;
        }
        set;
    }

    private Map<Id, FSL__Polygon__c> polygonsById {
        get{
            if(this.polygonsById == null) {
                this.polygonsById = new Map<Id,FSL__Polygon__c>();
                if(!this.allPolygonsId.isEmpty()){                    
                    for(FSL__Polygon__c polygonRec : [SELECT Id,FSL__Service_Territory__r.TerritoryGroup__c,FSL__Service_Territory__c FROM FSL__Polygon__c WHERE Id IN :this.allPolygonsId WITH SYSTEM_MODE]){
                        this.polygonsById.put(polygonRec.Id, polygonRec);
                    }
                }
            }
            return this.polygonsById;
        }
        set;
    }

    public Map<Id, Id> serviceTerritoryIdByWoId{
        get{
            this.serviceTerritoryIdByWoId = new Map<Id, Id>();
            for(WorkOrder woRec : this.woList){
                if(woRec.WorkTypeId == null || woRec.longitude == null || woRec.latitude == null){
                    this.serviceTerritoryIdByWoId.put(woRec.Id, null);
                }else{
                    for(Id polygonId : this.polygonsIdByWoId.get(woRec.Id)){
                        if(this.polygonsById.get(polygonId).FSL__Service_Territory__r.TerritoryGroup__c == this.woMap.get(woRec.Id).WorkType.TerritoryGroup__c){
                            this.serviceTerritoryIdByWoId.put(woRec.Id, this.polygonsById.get(polygonId).FSL__Service_Territory__c);
                            break;
                        }
                    }
                }
            }
            return this.serviceTerritoryIdByWoId;
        }
        set;
    }

    public WorkOrderServiceTerritoryMapService(List<WorkOrder> woList) {
        this.woList = new List<WorkOrder>(woList);
    }

    public WorkOrderServiceTerritoryMapService(List<WorkOrder> woList, Map<Id, WorkOrder> woMap) {
        this.woList = new List<WorkOrder>(woList);
        this.woMap = woMap;
    }



}
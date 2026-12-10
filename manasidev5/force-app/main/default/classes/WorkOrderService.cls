public with sharing class WorkOrderService {
    private List<Id> workOrderIds;
    public WorkOrderService(List<Id> workOrderIds) {
        this.workOrderIds = workOrderIds;
    }

    public void updateWorkOrdersToIssuedStatus(){
        List<WorkOrder> workOrdersToUpdate = new List<WorkOrder>();
        for(Id woId : workOrderIds ){
            WorkOrder wo = new WorkOrder(Id = woId);
            wo.JobIssueStatus__c = WorkOrderDecorator.JOB_STATUS_ISSUED;
            workOrdersToUpdate.add(wo); 
        }
        if(!workOrdersToUpdate.isEmpty()){
            Database.update(workOrdersToUpdate, AccessLevel.SYSTEM_MODE); 
        }
    }
}
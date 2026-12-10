@isTest 
public with sharing class WorkOrderServiceTest {

    @isTest
    static void testUpdateWorkOrdersToIssuedStatus(){
        TriggerBase.bypass('WorkOrder');
        List<Id> workOrderIds = new List<Id>();
        List<WorkOrder> workOrders = new List<WorkOrder>();
        Test.startTest();
            for(integer i=0; i<5; i++){
                workOrders.add(UthWorkOrder.build('12345' + i));
            }
            insert workOrders;
            for(WorkOrder wo : workOrders){
                workOrderIds.add(wo.Id);
            }
            WorkOrderService workOrderService = new WorkOrderService(workOrderIds);
            workOrderService.updateWorkOrdersToIssuedStatus();
        Test.stopTest();
        TriggerBase.clearBypass('WorkOrder');
        workOrders = UthWorkOrder.getAllWOsWithSAs();
        for(WorkOrder wo : workOrders){
            Assert.areEqual(WorkOrderDecorator.JOB_STATUS_ISSUED, wo.JobIssueStatus__c, 'Job issue status should be set to issued');
        }
    }
}
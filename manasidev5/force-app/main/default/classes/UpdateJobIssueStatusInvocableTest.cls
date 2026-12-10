@isTest
public with sharing class UpdateJobIssueStatusInvocableTest {
    @isTest
    static void testUpdateJobIssueStatus() {
        TriggerBase.bypass('WorkOrder');
        List<Id> workOrderIds = new List<Id>();
        List<WorkOrder> workOrders = new List<WorkOrder>();
        Test.startTest();
            
            WorkOrder workOrder = UthWorkOrder.build('12345');
            insert workOrder;
            workOrderIds.add(workOrder.Id);
            UpdateJobIssueStatusInvocable invocable = new UpdateJobIssueStatusInvocable();
            List<UpdateJobIssueStatusInvocable.InputWrapper> inputWrappers = new List<UpdateJobIssueStatusInvocable.InputWrapper>();
            for(Id woId : workOrderIds){
                UpdateJobIssueStatusInvocable.InputWrapper inputWrapper = new UpdateJobIssueStatusInvocable.InputWrapper();
                inputWrapper.workOrderId = woId;
                inputWrappers.add(inputWrapper);
            }
            UpdateJobIssueStatusInvocable.updateJobIssueStatus(inputWrappers);
        Test.stopTest();
        TriggerBase.clearBypass('WorkOrder');
        workOrders = UthWorkOrder.getAllWOsWithSAs();
        for(WorkOrder wo : workOrders){
            Assert.areEqual(WorkOrderDecorator.JOB_STATUS_ISSUED, wo.JobIssueStatus__c, 'Job issue status should be set to issued');
        }
    }
}
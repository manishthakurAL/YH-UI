public with sharing class UpdateJobIssueStatusInvocable {
   
   @InvocableMethod(label='Update Job Issue Status to Issued')
    public static void updateJobIssueStatus(List<InputWrapper> inputWrappers) {
        try{
            if(inputWrappers != null && !inputWrappers.isEmpty()){
                List<Id> workOrderIds = inputWrappers[0].workOrderId != null ? new List<Id>{inputWrappers[0].workOrderId} : new List<Id>();
                if(workOrderIds != null && !workOrderIds.isEmpty()){
                    WorkOrderService workOrderService = new WorkOrderService(workOrderIds);
                    workOrderService.updateWorkOrdersToIssuedStatus();
                }
            }
        }catch(Exception e){
            throw new AuraHandledException('Error while updating Job Issue Status: ' + e.getMessage());
        }
    }
   
    public class InputWrapper{
        @InvocableVariable(label='Id' description='work order IDs' required=true)
        public Id workOrderId;
    }
}
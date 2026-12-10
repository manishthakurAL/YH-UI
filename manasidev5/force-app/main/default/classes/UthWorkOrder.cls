@isTest
public with sharing class UthWorkOrder {
    
    public static WorkOrder build(string OrchardJobNumber){
        WorkOrder wo = new WorkOrder();
        wo.OrchardJobNumber__c = OrchardJobNumber;
        wo.PropertyNumber__c = 'PN01';
        return wo;
    }
    
    public static WorkOrder create(string OrchardJobNumber){
        WorkOrder wo = build(OrchardJobNumber);
        Insert wo;
        return wo;
    }
    
   public static WorkOrder create(string OrchardJobNumber, string propertyNumber, string wtName){
        WorkOrder wo = build(OrchardJobNumber);
        wo.PropertyNumber__c = propertyNumber;
        wo.MainTrade__c = wtName;
        Insert wo;
        return wo;
    }
    
    public static WorkOrder create(string OrchardJobNumber, string propertyNumber, string wtName, string ApplicableWorkPlan,Integer Duration){
        WorkOrder wo = build(OrchardJobNumber);
        wo.PropertyNumber__c = propertyNumber;
        wo.MainTrade__c = wtName;
        wo.WorkTypeId = UthWorkType.create(wtName, Duration, ApplicableWorkPlan).Id;
        Insert wo;
        return wo;
    }
    
    public static WorkOrder create(string OrchardJobNumber, string propertyNumber, string wtName, string lat, string lon){
        WorkOrder wo = build(OrchardJobNumber);
        wo.PropertyNumber__c = propertyNumber;
        wo.MainTrade__c = wtName;
        wo.latitude = double.valueOf(lat);
        wo.longitude = double.valueOf(lon);
        Insert wo;
        return wo;
    }
    
    public static WorkOrder create(string OrchardJobNumber, Id pbId, Date reportedDate){
        WorkOrder wo = build(OrchardJobNumber);
        wo.Pricebook2Id = pbId;
        wo.ReportedDate__c = reportedDate;
        Insert wo;
        return wo;
    }

     public static WorkOrder build(string OrchardJobNumber, Id pbId, Date reportedDate, String status){
        WorkOrder wo = build(OrchardJobNumber);
        wo.Pricebook2Id = pbId;
        wo.ReportedDate__c = reportedDate;
        wo.Status = status;
        return wo;
    }

    public static WorkOrder create(string OrchardJobNumber, Id pbId, Date reportedDate, String status){
        WorkOrder wo = build(OrchardJobNumber);
        wo.Pricebook2Id = pbId;
        wo.ReportedDate__c = reportedDate;
        wo.Status = status;
        Insert wo;
        return wo;
    }

    public static WorkOrder issueWorkOrder(Id workOrderId){
        WorkOrder wo = new WorkOrder(Id = workOrderId, 
            JobIssueStatus__c = WorkOrderDecorator.JOB_STATUS_ISSUED
        );
        update wo;
        return wo;
    }

    public static WorkOrder updateWOStatus(Id workOrderId, String status){
        WorkOrder wo = new WorkOrder(Id = workOrderId, 
            Status = status
        );
        update wo;
        return wo;
    }

    public static WorkOrder claimWorkOrder(Id workOrderId){
        WorkOrder wo = new WorkOrder(Id = workOrderId,
            IntegrationStatus__c = SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_IN_PROGRESS,
            LastSynchDirection__c = SObjectRecordChangeDetectorDecorator.LAST_SYNCH_DIRECTION_SF_TO_EXTERNAL_ASYNC_CLAIMED,
            LastMuleSoftIntStatusTSinMS__c = (Decimal) System.currentTimeMillis()
        );
        update wo;
        return wo;
    }

    public static WorkOrder synchSuccessfullyWithOrcahrd(Id workOrderId, String orchardJobNumber){
        WorkOrder wo = new WorkOrder(Id = workOrderId,
            OrchardJobNumber__c = orchardJobNumber,
            IntegrationStatus__c = SObjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_SYNCHED,
            LastSynchDirection__c = SObjectRecordChangeDetectorDecorator.LAST_SYNCH_DIRECTION_SF_TO_EXTERNAL_ASYNC_CLAIMED,
            LastMuleSoftIntStatusTSinMS__c = (Decimal) System.currentTimeMillis()
        );
        update wo;
        return wo;
    }
    
    public static WorkOrder getWorkOrder(Id workOrderId){
        return [SELECT Id, Status, OrchardJobNumber__c, IntegrationStatus__c, LastSynchDirection__c, LastSalesforceIntStatusTSinMS__c
                FROM WorkOrder WHERE Id = :workOrderId];
    }
  
    public static list<WorkOrder> getAllWOsWithSAs(){
        return Database.query('SELECT '+
                String.join(new List<String>(WorkOrder.getSObjectType().getDescribe().fields.getMap().keySet()), ',')
                + ',(SELECT '
                + String.join(new List<String>(ServiceAppointment.getSObjectType().getDescribe().fields.getMap().keySet()), ',')
                + ' FROM ServiceAppointments)'
                + ' FROM WorkOrder');
    }

    public static WorkOrder getById(Id workOrderId){
        return [SELECT Id, CaseId, OrchardJobNumber__c FROM WorkOrder WHERE Id = :workOrderId];
    }

}
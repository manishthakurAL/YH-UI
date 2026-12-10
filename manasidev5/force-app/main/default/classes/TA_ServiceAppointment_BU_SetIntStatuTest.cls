@isTest
private class TA_ServiceAppointment_BU_SetIntStatuTest {

    @TestSetup
    static void dataSetup() {
        TriggerBase.bypass('ServiceAppointment');

        FSL.GlobalAPIS.addStatusTransition(ServiceAppointmentDecorator.STATUS_NONE, ServiceAppointmentDecorator.STATUS_CANNOT_COMPLETE);
        FSL.GlobalAPIS.addStatusTransition(ServiceAppointmentDecorator.STATUS_NONE, ServiceAppointmentDecorator.STATUS_COMPLETED);
        FSL.GlobalAPIS.addStatusTransition(ServiceAppointmentDecorator.STATUS_NONE, ServiceAppointmentDecorator.STATUS_CANCELED);
        
        UthFieldService.basicSetup();
        WorkPlanTemplate wpt = UthWorkPlanTemplate.setupWorkPlanStepTemplate();

        WorkOrder wo1 = UthWorkOrder.create('ORCH01');
        list<ServiceAppointment> saList = UthServiceAppointment.create(new map<Id, Integer>{wo1.Id=>3});
        saList[0] = UthServiceAppointment.assign(saList[0], 'ORCH'+saList[0].Id, ServiceAppointmentDecorator.STATUS_COMPLETED, ServiceAppointmentDecorator.INT_STATUS_AMEND);
        saList[1] = UthServiceAppointment.assign(saList[1], 'ORCH'+saList[1].Id, ServiceAppointmentDecorator.STATUS_CANCELED, ServiceAppointmentDecorator.INT_STATUS_AMEND);
        saList[2] = UthServiceAppointment.assign(saList[2], 'ORCH'+saList[2].Id, ServiceAppointmentDecorator.STATUS_CANNOT_COMPLETE, ServiceAppointmentDecorator.INT_STATUS_AMEND);
        database.update(saList, true, AccessLevel.SYSTEM_MODE);
        TriggerBase.clearBypass('ServiceAppointment');
    }

    @isTest
    static void testSetIntStatusPositive() {
        list<ServiceAppointment> saList = UthServiceAppointment.getAll();
        for(ServiceAppointment saRec : saList){
            saRec.IntegrationStatus__c = ServiceAppointmentDecorator.INT_STATUS_SYNCED;
            saRec.LastSynchDirection__c = ServiceAppointmentDecorator.SYNC_FROM_SALESFORCE_TO_EXTERNAL;
        }

        Test.StartTest();
        database.update(saList, true, AccessLevel.SYSTEM_MODE);
        Test.StopTest();

        list<ServiceAppointment> saListAfterUpdate = UthServiceAppointment.getAll();
        for(ServiceAppointment saRec : saListAfterUpdate){
            if(saRec.StatusCategory == ServiceAppointmentDecorator.STATUS_CAT_CANNOT_COMPLETE){
                system.assertEquals(ServiceAppointmentDecorator.INT_STATUS_FAIL, saRec.IntegrationStatus__c, 'Service Appointment with StatusCategory Cannot Complete should have IntegrationStatus Fail');
            } else if(saRec.StatusCategory == ServiceAppointmentDecorator.STATUS_CAT_COMPLETED){
                system.assertEquals(ServiceAppointmentDecorator.INT_STATUS_COMPLETE, saRec.IntegrationStatus__c, 'Service Appointment with StatusCategory Completed should have IntegrationStatus Complete');
            } else if(saRec.StatusCategory == ServiceAppointmentDecorator.STATUS_CAT_CANCELED){
                system.assertEquals(ServiceAppointmentDecorator.INT_STATUS_CANCEL, saRec.IntegrationStatus__c, 'Service Appointment with StatusCategory Canceled should have IntegrationStatus Cancel');
            }
        }
    }

    @isTest
    static void testSetIntStatusNegative() {
        list<ServiceAppointment> saList = UthServiceAppointment.getAll();
        for(ServiceAppointment saRec : saList){
            saRec.IntegrationStatus__c = ServiceAppointmentDecorator.INT_STATUS_SYNCED;
        }

        Test.StartTest();
        database.update(saList, true, AccessLevel.SYSTEM_MODE);
        Test.StopTest();
        
        list<ServiceAppointment> saListAfterUpdate = UthServiceAppointment.getAll();
        for(ServiceAppointment saRec : saListAfterUpdate){
            if(saRec.StatusCategory == ServiceAppointmentDecorator.STATUS_CAT_CANNOT_COMPLETE){
                system.assertEquals(ServiceAppointmentDecorator.INT_STATUS_SYNCED, saRec.IntegrationStatus__c, 'Service Appointment with StatusCategory Cannot Complete should have IntegrationStatus Synced');
            } else if(saRec.StatusCategory == ServiceAppointmentDecorator.STATUS_CAT_COMPLETED){
                system.assertEquals(ServiceAppointmentDecorator.INT_STATUS_SYNCED, saRec.IntegrationStatus__c, 'Service Appointment with StatusCategory Completed should have IntegrationStatus Synced');
            } else if(saRec.StatusCategory == ServiceAppointmentDecorator.STATUS_CAT_CANCELED){
                system.assertEquals(ServiceAppointmentDecorator.INT_STATUS_SYNCED, saRec.IntegrationStatus__c, 'Service Appointment with StatusCategory Canceled should have IntegrationStatus Synced');
            }
        }
    }
}
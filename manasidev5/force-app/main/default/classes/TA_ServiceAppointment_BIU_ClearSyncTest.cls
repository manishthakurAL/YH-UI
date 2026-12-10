@isTest
private class TA_ServiceAppointment_BIU_ClearSyncTest {

    @isTest
    static void testBeforeInsert() {
        WorkOrder wo1 = UthWorkOrder.create('ORCH01');
        Test.startTest();
        UthServiceAppointment.create(wo1.Id, ServiceAppointmentDecorator.SYNC_FROM_SALESFORCE_TO_EXTERNAL);
        Test.stopTest();
        List<ServiceAppointment> saList = UthServiceAppointment.getAll();
        System.assertEquals(null, saList[0].LastSynchDirection__c, 'Last sync direction should be null');
    }

    @isTest
    static void testBeforeUpdate() {
        WorkOrder wo1 = UthWorkOrder.create('ORCH01');
        ServiceAppointment saRec = UthServiceAppointment.create(wo1.Id);
        saRec.LastSynchDirection__c = ServiceAppointmentDecorator.SYNC_FROM_SALESFORCE_TO_EXTERNAL;
        Test.startTest();
        database.update(saRec, true, AccessLevel.SYSTEM_MODE);
        Test.stopTest();
        
        List<ServiceAppointment> saList = UthServiceAppointment.getAll();
        System.assertEquals(null, saList[0].LastSynchDirection__c, 'Last sync direction should be null');
    }
}
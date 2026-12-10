@isTest
private class AwaabsHazardAutomationServiceTest {

    @testSetup
    static void setupTestData() {

        TriggerBase.bypass('Account');
        TriggerBase.bypass('Contact');

        Account account = UthAccount.build();
        insert account;

        Contact contact = UthContact.build(account.Id);
        insert contact;

        TriggerBase.clearBypass('Account');
        TriggerBase.clearBypass('Contact');

        TriggerBase.bypass('Case');
        List<Case> caseList = new List<Case>();
        caseList.add(UthCase.buildAwaabsLawHazardCase(contact.Id, CaseDecorator.PRIORITY_SIGNIFICANT, null));
        caseList.add(UthCase.buildAwaabsLawHazardCase(contact.Id, CaseDecorator.PRIORITY_EMERGENCY, null));
        caseList.add(UthCase.buildAwaabsLawHazardCase(contact.Id, CaseDecorator.PRIORITY_SLIGHT, null));
        insert caseList;
        TriggerBase.clearBypass('Case');
    }

    @isTest
    static void testEmergencyCaseMovesToActionTimeFrameYes() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_EMERGENCY)[0];
        caseRecord.AppointmentWithinTimeframes__c = CaseDecorator.YES;
        caseRecord.OrchardJobNumber__c = '12345';
        Test.startTest();
        new AwaabsHazardAutomationService(new List<Case> { caseRecord }).process();
        Test.stopTest();
        system.assertEquals(CaseDecorator.CASE_STATUS_AWAAB_ACTION, caseRecord.Status, 'Emergency priority case should move to action stage if required fields are populated');
    }

    @isTest
    static void testEmergencyCaseMovesToActionTimeFrameNo() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_EMERGENCY)[0];
        caseRecord.AppointmentWithinTimeframes__c = CaseDecorator.NO;
        caseRecord.MissedTimeframeReason__c = CaseDecorator.CASE_FIELD_MISSED_TIMEFRAME_REASON_OUTSIDE;
        caseRecord.OrchardJobNumber__c = '12345';
        Test.startTest();
        new AwaabsHazardAutomationService(new List<Case> { caseRecord }).process();
        Test.stopTest();
        system.assertEquals(CaseDecorator.CASE_STATUS_AWAAB_ACTION, caseRecord.Status, 'Emergency priority case should move to action stage if required fields are populated');
    }

    @isTest
    static void testEmergencyCassStaysNewToActionTimeFrameYes() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_EMERGENCY)[0];
        caseRecord.AppointmentWithinTimeframes__c = CaseDecorator.YES;
        Test.startTest();
        new AwaabsHazardAutomationService(new List<Case> { caseRecord }).process();
        Test.stopTest();
        system.assertEquals(CaseDecorator.STATUS_NEW, caseRecord.Status, 'Emergency priority case should stay in new stage if required fields are not populated');
    }

    @isTest
    static void testEmergencyCaseMovesStaysNewTimeFrameNo() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_EMERGENCY)[0];
        caseRecord.AppointmentWithinTimeframes__c = CaseDecorator.NO;
        caseRecord.OrchardJobNumber__c = '12345';
        Test.startTest();
        new AwaabsHazardAutomationService(new List<Case> { caseRecord }).process();
        Test.stopTest();
        system.assertEquals(CaseDecorator.STATUS_NEW, caseRecord.Status, 'Emergency priority case should stay in new stage if required fields are not populated');
    }

    @isTest
    static void testSignificantCaseMovesToActionTimeFrameYes() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_SIGNIFICANT)[0];
        caseRecord.AppointmentWithinTimeframes__c = CaseDecorator.YES;
        caseRecord.OrchardJobNumber__c = '12345';
        Test.startTest();
        new AwaabsHazardAutomationService(new List<Case> { caseRecord }).process();
        Test.stopTest();
        system.assertEquals(CaseDecorator.CASE_STATUS_AWAAB_ACTION, caseRecord.Status, 'Significant priority case should move to action stage if required fields are populated');
    }

    @isTest
    static void testSignificantCaseMovesToActionTimeFrameNo() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_SIGNIFICANT)[0];
        caseRecord.AppointmentWithinTimeframes__c = CaseDecorator.NO;
        caseRecord.MissedTimeframeReason__c = CaseDecorator.CASE_FIELD_MISSED_TIMEFRAME_REASON_OUTSIDE;
        caseRecord.OrchardJobNumber__c = '12345';
        Test.startTest();
        new AwaabsHazardAutomationService(new List<Case> { caseRecord }).process();
        Test.stopTest();
        system.assertEquals(CaseDecorator.CASE_STATUS_AWAAB_ACTION, caseRecord.Status, 'Significant priority case should move to action stage if required fields are populated');
    }

    @isTest
    static void testSignificantCaseStaysNewToActionTimeFrameYes() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_SIGNIFICANT)[0];
        caseRecord.AppointmentWithinTimeframes__c = CaseDecorator.YES;
        Test.startTest();
        new AwaabsHazardAutomationService(new List<Case> { caseRecord }).process();
        Test.stopTest();
        system.assertEquals(CaseDecorator.STATUS_NEW, caseRecord.Status, 'Significant priority case should stay in new stage if required fields are not populated');
    }

    @isTest
    static void testSignificantCaseStaysNewToActionTimeFrameNo() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_SIGNIFICANT)[0];
        caseRecord.AppointmentWithinTimeframes__c = CaseDecorator.NO;
        caseRecord.OrchardJobNumber__c = '12345';
        Test.startTest();
        new AwaabsHazardAutomationService(new List<Case> { caseRecord }).process();
        Test.stopTest();
        system.assertEquals(CaseDecorator.STATUS_NEW, caseRecord.Status, 'Significant priority case should stay in new stage if required fields are not populated');
    }

    @isTest
    static void testSlightPriorityCaseMovesToClosed() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_SLIGHT)[0];
        caseRecord.OrchardJobRequired__c = CaseDecorator.YES;
        caseRecord.OrchardJobNumber__c = '12345';
        Test.startTest();
        new AwaabsHazardAutomationService(new List<Case> { caseRecord }).process();
        Test.stopTest();
        system.assertEquals(CaseDecorator.STATUS_STAGE_CLOSED, caseRecord.Status, 'Slight priority case should move to closed stage if required fields are populated');
        system.assertEquals(CaseDecorator.CASE_CLOSURE_REASON_SLIGHT_PRIORITY_RA, caseRecord.ClosureReason__c, 'Slight priority case should have the correct closure reason');
        system.assertEquals(CaseDecorator.CASE_OUTCOME_HAZARD_EXEMPT, caseRecord.CaseOutcome__c, 'Slight priority case should have the correct case outcome');
    }   

    @isTest
    static void testSlightPriorityCaseNotMovesToClosed() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_SLIGHT)[0];
        caseRecord.OrchardJobRequired__c = CaseDecorator.YES;
        Test.startTest();
        new AwaabsHazardAutomationService(new List<Case> { caseRecord }).process();
        Test.stopTest();
        system.assertEquals(CaseDecorator.STATUS_NEW, caseRecord.Status, 'Slight priority case should not move to closed if required fields are not populated');
    }   

    @isTest
    static void testEmergencyPriorityCaseNotMovesToClosed() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_EMERGENCY)[0];
        caseRecord.OrchardJobRequired__c = CaseDecorator.YES;
        caseRecord.OrchardJobNumber__c = '12345';
        Test.startTest();
        new AwaabsHazardAutomationService(new List<Case> { caseRecord }).process();
        Test.stopTest();
        system.assertNotEquals(CaseDecorator.STATUS_STAGE_CLOSED, caseRecord.Status, 'Emergency priority case should not move to closed');
    }   

    @isTest
    static void testSignificantPriorityCaseNotMovesToClosed() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_SIGNIFICANT)[0];
        caseRecord.OrchardJobRequired__c = CaseDecorator.YES;
        caseRecord.OrchardJobNumber__c = '12345';
        Test.startTest();
        new AwaabsHazardAutomationService(new List<Case> { caseRecord }).process();
        Test.stopTest();
        system.assertNotEquals(CaseDecorator.STATUS_STAGE_CLOSED, caseRecord.Status, 'Significant priority case should not move to closed');
    }   

     @isTest
    static void testEmergencyCasePrevStatusActionMovingToNew() {
        Case caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_EMERGENCY)[0];
        caseRecord.AppointmentWithinTimeframes__c = CaseDecorator.NO;
        caseRecord.MissedTimeframeReason__c = CaseDecorator.CASE_FIELD_MISSED_TIMEFRAME_REASON_OUTSIDE;
        caseRecord.OrchardJobNumber__c = '12345';
        caseRecord.Status = CaseDecorator.CASE_STATUS_AWAAB_ACTION;
        TriggerBase.bypass('Case');
        update as system caseRecord;
        TriggerBase.clearBypass('Case');
        Test.startTest();
        try {
        caseRecord.Status = CaseDecorator.STATUS_NEW;
        update caseRecord;        
        } catch (Exception e) {
            Assert.isNotNull( e.getMessage(), 'Exception should be thrown when trying to move from action stage to new stage');
        }
        
        Test.stopTest();
        caseRecord = UthCase.getCasesByRecordType(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.PRIORITY_EMERGENCY)[0];
        system.assertEquals(CaseDecorator.CASE_STATUS_AWAAB_ACTION, caseRecord.Status, 'Stage should not move to new');
    }

}
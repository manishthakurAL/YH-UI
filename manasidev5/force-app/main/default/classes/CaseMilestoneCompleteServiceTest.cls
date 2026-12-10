@IsTest
private class CaseMilestoneCompleteServiceTest {

    private static final Datetime EMERGENCY_WORK_DATE = Datetime.newInstance(2026, 10, 1, 9, 0, 0);
    private static final Datetime INSPECTION_DATE = Datetime.newInstance(2026, 10, 2, 10, 0, 0);
    private static final Datetime REPAIR_BOOKED_DATE = Datetime.newInstance(2026, 10, 3, 11, 0, 0);
    private static final Datetime REPORT_SENT_DATE = Datetime.newInstance(2026, 10, 4, 12, 0, 0);
    private static final Datetime SAFETY_WORKS_DATE = Datetime.newInstance(2026, 10, 5, 13, 0, 0);
    private static final Datetime RELEVANT_WORK_DATE = Datetime.newInstance(2026, 10, 6, 14, 0, 0);

    private static final Map<String, Datetime> EXPECTED_DATES_BY_MILESTONE_NAME = new Map<String, Datetime>{
        CaseMilestoneDecorator.CASE_MILESTONE_EMERGENCY_WORK => EMERGENCY_WORK_DATE,
        CaseMilestoneDecorator.CASE_MILESTONE_INVESTIGATE_AND_IDENTIFY => INSPECTION_DATE,
        CaseMilestoneDecorator.CASE_MILESTONE_EMERGENCY_INVESTIGATION => INSPECTION_DATE,
        CaseMilestoneDecorator.CASE_MILESTONE_BEGIN_FURTHER_WORKS => REPAIR_BOOKED_DATE,
        CaseMilestoneDecorator.CASE_MILESTONE_CUSTOMER_REPORT => REPORT_SENT_DATE,
        CaseMilestoneDecorator.CASE_MILESTONE_SAFETY_WORKS => SAFETY_WORKS_DATE,
        CaseMilestoneDecorator.CASE_MILESTONE_START_FURTHER_WORKS => RELEVANT_WORK_DATE
    };

    @TestSetup
    static void makeData() {

        TriggerBase.bypass('Account');
        TriggerBase.bypass('Contact');

        Account account = UthAccount.build();
        insert account;

        Contact contact = UthContact.build(account.Id);
        insert contact;

        TriggerBase.clearBypass('Account');
        TriggerBase.clearBypass('Contact');

        insert UthEntitlement.buildAwaabsLawHazardEntitlement(account.Id);
    }

    @IsTest
    static void milestoneCompletionDatesUpdatedFromCaseFields() {

        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_EMERGENCY, EMERGENCY_WORK_DATE);

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());

        UthCaseMilestone.deliverMilestoneEvents(10);

        setCaseMilestoneFields(caseRecord, false, CaseDecorator.YES);

        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        update caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());

        Test.startTest();
        new CaseMilestoneCompleteService(new List<Id>{ caseRecord.Id }).execute();
        Test.stopTest();
        
        Map<String, CaseMilestone> milestonesByName = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id);

        for (CaseMilestone caseMilestone : milestonesByName.values()) {
            Assert.areEqual(
                EXPECTED_DATES_BY_MILESTONE_NAME.get(caseMilestone.MilestoneType.Name),
                caseMilestone.CompletionDate,
                'Incorrect completion date for milestone: ' + caseMilestone.MilestoneType.Name
            );
        }
    }

    @IsTest
    static void milestoneCompletionDatesUpdatedFromCaseFieldsNull() {

        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_EMERGENCY, EMERGENCY_WORK_DATE);

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());

        UthCaseMilestone.deliverMilestoneEvents(10);

        setCaseMilestoneFields(caseRecord, false, CaseDecorator.YES);

        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        update caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        new CaseMilestoneCompleteService(new List<Id>{ caseRecord.Id }).execute();
        
        setCaseMilestoneFields(caseRecord, true, null);

        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        update caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());

        Test.startTest();
        new CaseMilestoneCompleteService(new List<Id>{ caseRecord.Id }).execute();
        Test.stopTest();
        
        Map<String, CaseMilestone> milestonesByName = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id);

        for (CaseMilestone caseMilestone : milestonesByName.values()) {
            Assert.areEqual(null, caseMilestone.CompletionDate, caseMilestone.MilestoneType.Name +' should not be completed.');
        }
    }

    @IsTest
    static void testQueueableExecutesSuccessfully() {

        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_EMERGENCY, EMERGENCY_WORK_DATE);

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());

        Test.startTest();
        System.enqueueJob(new CaseMilestoneCompleteService.CaseMilestoneCompleteQueueable(new List<Id>{ caseRecord.Id }));
        Test.stopTest();

    }

    @IsTest
    static void testExecuteWithEmptyCaseIds() {

        Test.startTest();
        new CaseMilestoneCompleteService(new List<Id>()).execute();
        Test.stopTest();
    }

    @IsTest
    static void testInvocableExecute() {

        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_EMERGENCY, EMERGENCY_WORK_DATE);

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());

        Test.startTest();
        CaseMilestoneCompleteInvocable.execute(new List<Id>{ caseRecord.Id });
        Test.stopTest();

        AsyncApexJob job = UthAsyncApexJob.getJob('Queueable')[0];

        Assert.areEqual('Completed', job.Status, 'Queueable should execute successfully');
    }

    @IsTest
    static void executeWithEmptyCaseIds() {

        Test.startTest();
        CaseMilestoneCompleteInvocable.execute(new List<Id>());
        Test.stopTest();

        List<AsyncApexJob> jobs = UthAsyncApexJob.getJob('Queueable');

        Assert.areEqual(0, jobs.size(), 'No queueable should be enqueued when no Case Ids are supplied');
    }

    private static void setCaseMilestoneFields(Case caseRecord, Boolean setFieldsToNull, String furtherWorksRequired) {
        if (setFieldsToNull) {
            caseRecord.DatetimeInspectionCompleted__c = null;
            caseRecord.FurtherWorksRequired__c = furtherWorksRequired;
            caseRecord.DateandTimeEmergencyWorkStarted__c = null;
            caseRecord.DateRepairBookedWithCustomer__c = null;
            caseRecord.DateReportSentToCustomer__c = null;
            caseRecord.DateSafetyWorksCompleted__c = null;
            caseRecord.DateRelevantWorkorRepairBegan__c = null;
        } else {
            caseRecord.DatetimeInspectionCompleted__c = INSPECTION_DATE;
            caseRecord.FurtherWorksRequired__c = furtherWorksRequired;
            caseRecord.DateandTimeEmergencyWorkStarted__c = EMERGENCY_WORK_DATE;
            caseRecord.DateRepairBookedWithCustomer__c = REPAIR_BOOKED_DATE;
            caseRecord.DateReportSentToCustomer__c = REPORT_SENT_DATE;
            caseRecord.DateSafetyWorksCompleted__c = SAFETY_WORKS_DATE;
            caseRecord.DateRelevantWorkorRepairBegan__c = RELEVANT_WORK_DATE;
        }
    }
}
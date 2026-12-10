@isTest
private class AwaabsLawHazardSLACalcInspectionTest {

    private static final DateTime RECEIVED_DATE_TIME = DateTime.newInstance(2026, 9, 28, 10, 0, 0);
    private static final DateTime RECEIVED_NEXTDAY_DATE_TIME = DateTime.newInstance(2026, 9, 29, 10, 0, 0);
    private static final DateTime INSPECTION_DATE_TIME = DateTime.newInstance(2026, 10, 1, 10, 0, 0);
    private static final DateTime INSPECTION_DATE_TIME_NEW = DateTime.newInstance(2026, 10, 2, 10, 0, 0);
    private static final String MILESTONE_EMERGENCY_INVESTIGATION = 'Emergency Investigation to be carried out';
    private static final String MILESTONE_EMERGENCY_WORK = 'Emergency work to be carried out';
    private static final String MILESTONE_PRODUCE_CUSTOMER_REPORT = 'Produce the Customer Report';
    private static final String MILESTONE_BEGIN_FURTHER_WORKS = 'Begin or Take Steps to Begin Further Works';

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

        Case caseRecord = UthCase.buildAwaabsLawHazardCase(contact.Id, CaseDecorator.PRIORITY_EMERGENCY, RECEIVED_DATE_TIME);
        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        UthCaseMilestone.deliverMilestoneEvents(3);
    }

    @isTest
    static void testInspectionDateTimeChanged() {
        Case caseRecord = new Case(Id = UthCase.getAwaabsLawHazardCase().Id);
        UthCase.setInspectionCompleted(caseRecord, INSPECTION_DATE_TIME, CaseDecorator.YES);

        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        update caseRecord;
        UthCaseMilestone.deliverMilestoneEvents(3);

        Map<String, CaseMilestone> caseMilestonesByName = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id);
        Assert.areEqual(RECEIVED_NEXTDAY_DATE_TIME, caseMilestonesByName.get(MILESTONE_EMERGENCY_INVESTIGATION).TargetDate,
            'Emergency Investigation should end on Next Day Same Time');
        Assert.areEqual(RECEIVED_NEXTDAY_DATE_TIME, caseMilestonesByName.get(MILESTONE_EMERGENCY_WORK).TargetDate,
            'Emergency Work should end on Next Day Same Time');
        caseRecord.DatetimeInspectionCompleted__c = INSPECTION_DATE_TIME_NEW;

        Test.startTest();
        update caseRecord;
        UthCaseMilestone.deliverMilestoneEvents(3);
        Test.stopTest();
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        Map<String, CaseMilestone> caseMilestonesByNameChanged = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id);

        Assert.areEqual(RECEIVED_NEXTDAY_DATE_TIME, caseMilestonesByNameChanged.get(MILESTONE_EMERGENCY_INVESTIGATION).TargetDate,
            'Emergency Investigation should still end on Next Day Same Time');
        Assert.areEqual(true, caseMilestonesByNameChanged.get(MILESTONE_EMERGENCY_INVESTIGATION).IsCompleted,
            'Emergency Investigation should be completed as Inspection date is set');
        Assert.areEqual(RECEIVED_NEXTDAY_DATE_TIME, caseMilestonesByNameChanged.get(MILESTONE_EMERGENCY_WORK).TargetDate,
            'Emergency Work should still end on Next Day Same Time');
        Assert.areEqual(DateTime.newInstance(2026, 10, 7, 17, 0, 0), caseMilestonesByNameChanged.get(MILESTONE_PRODUCE_CUSTOMER_REPORT).TargetDate,
            'Produce the Customer Report should end on working day 3 after the new inspection date');
        Assert.areEqual(DateTime.newInstance(2026, 10, 9, 17, 0, 0), caseMilestonesByNameChanged.get(MILESTONE_BEGIN_FURTHER_WORKS).TargetDate,
            'Begin or Take Steps to Begin Further Works should end on working day 5 after the new inspection date');
    }
}
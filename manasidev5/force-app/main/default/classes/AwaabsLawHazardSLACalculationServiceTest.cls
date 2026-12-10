@isTest
public class AwaabsLawHazardSLACalculationServiceTest {

    private static final DateTime SERVICE_START_DATE_TIME = DateTime.newInstance(2026, 9, 28, 14, 0, 0);
    private static final DateTime EXISTING_SLA_START_DATE_TIME = DateTime.newInstance(2026, 9, 28, 14, 0, 0);
    private static final DateTime RECEIVED_DATE_TIME = DateTime.newInstance(2026, 9, 28, 10, 0, 0);
    private static final DateTime INSPECTION_DATE_TIME = DateTime.newInstance(2026, 10, 1, 10, 0, 0);
    private static final String MILESTONE_INVESTIGATE_AND_IDENTIFY = 'Investigate and Identify';
    private static final String MILESTONE_PRODUCE_CUSTOMER_REPORT = 'Produce the Customer Report';
    private static final String MILESTONE_SAFETY_WORKS = 'Safety Works to be carried out';
    private static final String MILESTONE_BEGIN_FURTHER_WORKS = 'Begin or Take Steps to Begin Further Works';
    private static final String MILESTONE_CUSTOMER_CONTACT = 'Customer Contact';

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

    private static AwaabsLawHazardSLACalculationService getService() {
        return new AwaabsLawHazardSLACalculationService(SERVICE_START_DATE_TIME);
    }

    @isTest
    static void testSLAStartIsReceivedDateOnCreate() {
        Case caseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME, null, null);

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, null);
        Test.stopTest();

        Assert.areEqual(RECEIVED_DATE_TIME, caseRecord.SLAStartDate__c, 'SLA start should be the original received date/time');
    }

    @isTest
    static void testSLAStartNotSetWithoutReceivedDate() {
        Case caseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_SIGNIFICANT);

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, null);
        Test.stopTest();

        Assert.isNull(caseRecord.SLAStartDate__c, 'SLA start should not be set until the original received date/time is populated');
    }

    @isTest
    static void testSLAStartIsReceivedDateWhenReceivedDateAddedLater() {
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_SIGNIFICANT);
        Case caseRecord = oldCaseRecord.clone(true, true);
        caseRecord.OriginalReceivedDateTime__c = RECEIVED_DATE_TIME;

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, new Map<Id, Case>{ oldCaseRecord.Id => oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(RECEIVED_DATE_TIME, caseRecord.SLAStartDate__c, 'SLA start should be set once the original received date/time is populated');
    }

    @isTest
    static void testSLAStartMovesToInspectionDateWhenInspectionCompleted() {
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME, null, RECEIVED_DATE_TIME);
        Case caseRecord = oldCaseRecord.clone(true, true);
        caseRecord.DatetimeInspectionCompleted__c = INSPECTION_DATE_TIME;

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, new Map<Id, Case>{ oldCaseRecord.Id => oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(INSPECTION_DATE_TIME, caseRecord.SLAStartDate__c, 'SLA start should move to the inspection completed date/time');
    }

    @isTest
    static void testSLAStartIsInspectionDateWhenFurtherWorksSetLater() {
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_SIGNIFICANT, null, INSPECTION_DATE_TIME, RECEIVED_DATE_TIME);
        Case caseRecord = oldCaseRecord.clone(true, true);
        caseRecord.FurtherWorksRequired__c = CaseDecorator.YES;

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, new Map<Id, Case>{ oldCaseRecord.Id => oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(INSPECTION_DATE_TIME, caseRecord.SLAStartDate__c, 'Further works milestones should start from the inspection date/time');
    }

    @isTest
    static void testSLAStartUnchangedWhenFurtherWorksSetToNo() {
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_SIGNIFICANT, null, INSPECTION_DATE_TIME, RECEIVED_DATE_TIME);
        oldCaseRecord.FurtherWorksRequired__c = CaseDecorator.YES;
        Case caseRecord = oldCaseRecord.clone(true, true);
        caseRecord.FurtherWorksRequired__c = CaseDecorator.NO;

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, new Map<Id, Case>{ oldCaseRecord.Id => oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(RECEIVED_DATE_TIME, caseRecord.SLAStartDate__c, 'SLA start should not change when further works are no longer required');
    }

    @isTest
    static void testPriorityChangedToSignificantUsesInspectionDate() {
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_EMERGENCY, RECEIVED_DATE_TIME, INSPECTION_DATE_TIME, null);
        Case caseRecord = oldCaseRecord.clone(true, true);
        caseRecord.Priority = CaseDecorator.PRIORITY_SIGNIFICANT;

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, new Map<Id, Case>{ oldCaseRecord.Id => oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(INSPECTION_DATE_TIME, caseRecord.SLAStartDate__c, 'SLA start should be the inspection date/time once inspected');
    }

    @isTest
    static void testUnrelatedUpdateDoesNotChangeSLAStart() {
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME, null, EXISTING_SLA_START_DATE_TIME);
        Case caseRecord = oldCaseRecord.clone(true, true);
        caseRecord.Subject = 'Updated subject';

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, new Map<Id, Case>{ oldCaseRecord.Id => oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(EXISTING_SLA_START_DATE_TIME, caseRecord.SLAStartDate__c, 'SLA start should not change on an unrelated update');
    }

    @isTest
    static void testNonSignificantPriorityIsIgnored() {
        Case caseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_SLIGHT, RECEIVED_DATE_TIME, null, null);

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, null);
        Test.stopTest();

        Assert.isNull(caseRecord.SLAStartDate__c, 'Only Significant cases get these milestones');
    }

    @isTest
    static void testOtherRecordTypeIsIgnored() {
        Case caseRecord = UthCase.buildCaseWithFakeId(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW, CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME, null, null);

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, null);
        Test.stopTest();

        Assert.isNull(caseRecord.SLAStartDate__c, 'Only Awaab\'s Law Hazard cases get these milestones');
    }

    @isTest
    static void testTriggerActionsDelegateToService() {
        Case insertedCase = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME, null, null);
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_SIGNIFICANT);
        Case updatedCase = oldCaseRecord.clone(true, true);
        updatedCase.DatetimeInspectionCompleted__c = INSPECTION_DATE_TIME;

        Test.startTest();
        new TA_Case_BI_CalculateAwaabsLawHazardSLA().beforeInsert(new List<Case>{ insertedCase });
        new TA_Case_BU_CalculateAwaabsLawHazardSLA().beforeUpdate(new List<Case>{ updatedCase }, new List<Case>{ oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(RECEIVED_DATE_TIME, insertedCase.SLAStartDate__c, 'Before insert should set the SLA start');
        Assert.areEqual(INSPECTION_DATE_TIME, updatedCase.SLAStartDate__c, 'Before update should set the SLA start');
    }

    @isTest
    static void testInvestigateAndIdentifyMilestoneEndsTenWorkingDaysAfterReceived() {
        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME);

        Test.startTest();
        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        Test.stopTest();

        CaseMilestone investigateMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_INVESTIGATE_AND_IDENTIFY);
        Assert.isNotNull(investigateMilestone, 'Investigate and Identify milestone should be created');
        Assert.areEqual(RECEIVED_DATE_TIME, investigateMilestone.StartDate, 'Investigate and Identify should start from the received date/time');
        Assert.areEqual(DateTime.newInstance(2026, 10, 12, 17, 0, 0), investigateMilestone.TargetDate, 'Investigate and Identify should end on working day 10');
    }

    @isTest
    static void testInvestigateAndIdentifyMilestoneNotCreatedWithoutReceivedDate() {
        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_SIGNIFICANT, null);

        Test.startTest();
        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        Test.stopTest();

        Assert.isFalse(UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).containsKey(MILESTONE_INVESTIGATE_AND_IDENTIFY),
            'Investigate and Identify should not be created until the received date/time is populated');
    }

    @isTest
    static void testInspectionMilestonesEndFromInspectionCompleted() {
        Id adminUserId;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            adminUserId = UthUser.createNonAdminUser(UserDecorator.ROLE_CUSTOMER_EXPERIENCE_MANAGER, UserDecorator.PROFILE_SYSTEM_ADMINISTRATOR);
            Id permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_DMC_CASE_UPDATE).Id;
            PermissionSetAssignment permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(adminUserId, permissionSetId);
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(adminUserId, permissionSetId);
            }
        }
        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME);

        Test.startTest();
        System.runAs(new User(Id = adminUserId)) {
        	MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
            insert caseRecord;
        	MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
            UthCaseMilestone.deliverMilestoneEvents(3);
            UthCase.setInspectionCompleted(caseRecord, INSPECTION_DATE_TIME, CaseDecorator.YES);
        	MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            update caseRecord;
        	MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        }
        Test.stopTest();

        Map<String, CaseMilestone> caseMilestonesByName = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id);
        Assert.areEqual(DateTime.newInstance(2026, 10, 12, 17, 0, 0), caseMilestonesByName.get(MILESTONE_INVESTIGATE_AND_IDENTIFY).TargetDate,
            'Investigate and Identify should still end 10 working days after the received date/time');
        Assert.areEqual(DateTime.newInstance(2026, 10, 6, 17, 0, 0), caseMilestonesByName.get(MILESTONE_PRODUCE_CUSTOMER_REPORT).TargetDate,
            'Produce the Customer Report should end on working day 3 after inspection');
        Assert.areEqual(DateTime.newInstance(2026, 10, 8, 17, 0, 0), caseMilestonesByName.get(MILESTONE_SAFETY_WORKS).TargetDate,
            'Safety Works should end on working day 5 after inspection');
        Assert.areEqual(DateTime.newInstance(2026, 10, 8, 17, 0, 0), caseMilestonesByName.get(MILESTONE_BEGIN_FURTHER_WORKS).TargetDate,
            'Begin or Take Steps to Begin Further Works should end on working day 5 after inspection');
        Assert.areEqual(DateTime.newInstance(2026, 10, 15, 17, 0, 0), caseMilestonesByName.get(MILESTONE_CUSTOMER_CONTACT).TargetDate,
            'Customer Contact should end on working day 10 after inspection');
    }
}
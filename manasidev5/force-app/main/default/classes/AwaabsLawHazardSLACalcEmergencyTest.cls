@isTest
private class AwaabsLawHazardSLACalcEmergencyTest {

    private static final DateTime SERVICE_START_DATE_TIME = DateTime.newInstance(2026, 9, 28, 14, 0, 0);
    private static final DateTime EXISTING_SLA_START_DATE_TIME = DateTime.newInstance(2026, 9, 28, 14, 0, 0);
    private static final DateTime RECEIVED_DATE_TIME = DateTime.newInstance(2026, 9, 28, 10, 0, 0);
    private static final DateTime RECEIVED_NEXTDAY_DATE_TIME = DateTime.newInstance(2026, 9, 29, 10, 0, 0);
    private static final DateTime INSPECTION_DATE_TIME = DateTime.newInstance(2026, 10, 1, 10, 0, 0);
    private static final DateTime INSPECTION_DATE_TIME_NEW = DateTime.newInstance(2026, 10, 2, 10, 0, 0);
    private static final String MILESTONE_INVESTIGATE_AND_IDENTIFY = 'Investigate and Identify';
    private static final String MILESTONE_SAFETY_WORKS = 'Safety Works to be carried out';
    private static final String MILESTONE_EMERGENCY_INVESTIGATION = 'Emergency Investigation to be carried out';
    private static final String MILESTONE_EMERGENCY_WORK = 'Emergency work to be carried out';
    private static final String MILESTONE_PRODUCE_CUSTOMER_REPORT = 'Produce the Customer Report';
    private static final String MILESTONE_BEGIN_FURTHER_WORKS = 'Begin or Take Steps to Begin Further Works';
    private static final String MILESTONE_CUSTOMER_CONTACT = 'Customer Contact';
    private static final String MILESTONE_COMPLETE_FURTHER_WORKS = 'Complete Further Works';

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
    static void testSLAStartIsReceivedDateOnCreateEmergency() {
        Case caseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_EMERGENCY, RECEIVED_DATE_TIME, null, null);

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, null);
        Test.stopTest();

        Assert.areEqual(RECEIVED_DATE_TIME, caseRecord.SLAStartDate__c, 'SLA start should be the original received date/time');
    }

    @isTest
    static void testSLAStartNotSetWithoutReceivedDateEmergency() {
        Case caseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_EMERGENCY);

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, null);
        Test.stopTest();

        Assert.isNull(caseRecord.SLAStartDate__c, 'SLA start should not be set until the original received date/time is populated');
    }

    @isTest
    static void testSLAStartIsReceivedDateWhenReceivedDateAddedLaterEmergency() {
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_EMERGENCY);
        Case caseRecord = oldCaseRecord.clone(true, true);
        caseRecord.OriginalReceivedDateTime__c = RECEIVED_DATE_TIME;

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, new Map<Id, Case>{ oldCaseRecord.Id => oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(RECEIVED_DATE_TIME, caseRecord.SLAStartDate__c, 'SLA start should be set once the original received date/time is populated');
    }

    @isTest
    static void testSLAStartMovesToInspectionDateWhenInspectionCompletedEmergency() {
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_EMERGENCY, RECEIVED_DATE_TIME, null, RECEIVED_DATE_TIME);
        Case caseRecord = oldCaseRecord.clone(true, true);
        caseRecord.DatetimeInspectionCompleted__c = INSPECTION_DATE_TIME;

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, new Map<Id, Case>{ oldCaseRecord.Id => oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(INSPECTION_DATE_TIME, caseRecord.SLAStartDate__c, 'SLA start should move to the inspection completed date/time');
    }

    @isTest
    static void testSLAStartIsInspectionDateWhenFurtherWorksSetLaterEmergency() {
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_EMERGENCY, null, INSPECTION_DATE_TIME, RECEIVED_DATE_TIME);
        Case caseRecord = oldCaseRecord.clone(true, true);
        caseRecord.FurtherWorksRequired__c = CaseDecorator.YES;

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, new Map<Id, Case>{ oldCaseRecord.Id => oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(INSPECTION_DATE_TIME, caseRecord.SLAStartDate__c, 'Further works milestones should start from the inspection date/time');
    }

    @isTest
    static void testSLAStartUnchangedWhenFurtherWorksSetToNoEmergency() {
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_EMERGENCY, null, INSPECTION_DATE_TIME, RECEIVED_DATE_TIME);
        oldCaseRecord.FurtherWorksRequired__c = CaseDecorator.YES;
        Case caseRecord = oldCaseRecord.clone(true, true);
        caseRecord.FurtherWorksRequired__c = CaseDecorator.NO;

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, new Map<Id, Case>{ oldCaseRecord.Id => oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(RECEIVED_DATE_TIME, caseRecord.SLAStartDate__c, 'SLA start should not change when further works are no longer required');
    }

    @isTest
    static void testPriorityChangedToEmergencyUsesInspectionDate() {
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME, INSPECTION_DATE_TIME, null);
        Case caseRecord = oldCaseRecord.clone(true, true);
        caseRecord.Priority = CaseDecorator.PRIORITY_EMERGENCY;

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, new Map<Id, Case>{ oldCaseRecord.Id => oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(INSPECTION_DATE_TIME, caseRecord.SLAStartDate__c, 'SLA start should be the inspection date/time once inspected');
    }

    @isTest
    static void testUnrelatedUpdateDoesNotChangeSLAStartEmergency() {
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_EMERGENCY, RECEIVED_DATE_TIME, null, EXISTING_SLA_START_DATE_TIME);
        Case caseRecord = oldCaseRecord.clone(true, true);
        caseRecord.Subject = 'Updated subject';

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, new Map<Id, Case>{ oldCaseRecord.Id => oldCaseRecord });
        Test.stopTest();

        Assert.areEqual(EXISTING_SLA_START_DATE_TIME, caseRecord.SLAStartDate__c, 'SLA start should not change on an unrelated update');
    }

    @isTest
    static void testOtherRecordTypeIsIgnoredEmergency() {
        Case caseRecord = UthCase.buildCaseWithFakeId(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW, CaseDecorator.PRIORITY_EMERGENCY, RECEIVED_DATE_TIME, null, null);

        Test.startTest();
        getService().calculateSLADates(new List<Case>{ caseRecord }, null);
        Test.stopTest();

        Assert.isNull(caseRecord.SLAStartDate__c, 'Only Awaab\'s Law Hazard cases get these milestones');
    }

    @isTest
    static void testTriggerActionsDelegateToServiceEmergency() {

        Case insertedCase = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_EMERGENCY, RECEIVED_DATE_TIME, null, null);
        Case oldCaseRecord = UthCase.buildAwaabsLawHazardCaseWithFakeId(CaseDecorator.PRIORITY_EMERGENCY);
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
    static void testEmergencyMilestoneEndsAfterReceivedEmergency() {
        
        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_EMERGENCY, RECEIVED_DATE_TIME);

        Test.startTest();
        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        Test.stopTest();

        CaseMilestone investigateMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_EMERGENCY_INVESTIGATION);
        Assert.isNotNull(investigateMilestone, 'Emergency Investigation milestone should be created');
        Assert.areEqual(RECEIVED_DATE_TIME, investigateMilestone.StartDate, 'Emergency Investigation should start from the received date/time');
        Assert.areEqual(RECEIVED_NEXTDAY_DATE_TIME, investigateMilestone.TargetDate, 'Emergency Investigation should end on Next Day Same Time');

        CaseMilestone emergencyWorkMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_EMERGENCY_WORK);
        Assert.isNotNull(emergencyWorkMilestone, 'Emergency Work milestone should be created');
        Assert.areEqual(RECEIVED_DATE_TIME, emergencyWorkMilestone.StartDate, 'Emergency Work should start from the received date/time');
        Assert.areEqual(RECEIVED_NEXTDAY_DATE_TIME, emergencyWorkMilestone.TargetDate, 'Emergency Work should end on Next Day Same Time');
        
    }

    @isTest
    static void testInspectionMilestonesEndFromInspectionCompletedEmergency() {
        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_EMERGENCY, RECEIVED_DATE_TIME);

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());

        UthCaseMilestone.deliverMilestoneEvents(3);
        UthCase.setInspectionCompleted(caseRecord, INSPECTION_DATE_TIME, CaseDecorator.YES);

        Test.startTest();
        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        update caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        Test.stopTest();

        Map<String, CaseMilestone> caseMilestonesByName = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id);
        Assert.areEqual(RECEIVED_NEXTDAY_DATE_TIME, caseMilestonesByName.get(MILESTONE_EMERGENCY_INVESTIGATION).TargetDate,
            'Emergency Investigation should still end on Next Day Same Time');
        Assert.areEqual(RECEIVED_NEXTDAY_DATE_TIME, caseMilestonesByName.get(MILESTONE_EMERGENCY_WORK).TargetDate,
            'Emergency Work should still end on Next Day Same Time');
        Assert.areEqual(DateTime.newInstance(2026, 10, 6, 17, 0, 0), caseMilestonesByName.get(MILESTONE_PRODUCE_CUSTOMER_REPORT).TargetDate,
            'Produce the Customer Report should end on working day 3 after inspection');
        Assert.areEqual(DateTime.newInstance(2026, 10, 8, 17, 0, 0), caseMilestonesByName.get(MILESTONE_BEGIN_FURTHER_WORKS).TargetDate,
            'Begin or Take Steps to Begin Further Works should end on working day 5 after inspection');
    }        

    @isTest
    static void testEmergencyToSignificantPriorityChange() {
        
        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_EMERGENCY, RECEIVED_DATE_TIME);

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        caseRecord.Priority = CaseDecorator.PRIORITY_SIGNIFICANT;
        Test.startTest();
        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.bypass(TA_Case_BU_AwaabReasonPriorityChangeReqd.class.getName());
        update caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.clearBypass(TA_Case_BU_AwaabReasonPriorityChangeReqd.class.getName());
        Test.stopTest();

        CaseMilestone emergencyInvestigateMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_EMERGENCY_INVESTIGATION);
        Assert.isNull(emergencyInvestigateMilestone, 'Emergency Investigation milestone should be removed');

        CaseMilestone emergencyWorkMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_EMERGENCY_WORK);
        Assert.isNull(emergencyWorkMilestone, 'Emergency Work milestone should be removed');        

        CaseMilestone investigateMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_INVESTIGATE_AND_IDENTIFY);
        Assert.isNotNull(investigateMilestone, 'Investigate and Identify milestone should be created');
        Assert.areEqual(RECEIVED_DATE_TIME, investigateMilestone.StartDate, 'Investigate and Identify should start from the received date/time');
        Assert.areEqual(DateTime.newInstance(2026, 10, 12, 17, 0, 0), investigateMilestone.TargetDate, 'Investigate and Identify should end on working day 10');
    }

    @isTest
    static void testSignificantToEmergencyPriorityChange() {
        
        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME);

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        caseRecord.Priority = CaseDecorator.PRIORITY_EMERGENCY;
        Test.startTest();
        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.bypass(TA_Case_BU_AwaabReasonPriorityChangeReqd.class.getName());
        update caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.clearBypass(TA_Case_BU_AwaabReasonPriorityChangeReqd.class.getName());
        Test.stopTest();

        CaseMilestone emergencyInvestigateMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_EMERGENCY_INVESTIGATION);
        Assert.isNull(emergencyInvestigateMilestone, 'Emergency Investigation milestone should not be created');

        CaseMilestone emergencyWorkMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_EMERGENCY_WORK);
        Assert.isNull(emergencyWorkMilestone, 'Emergency Work milestone should not be created');        

        CaseMilestone investigateMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_INVESTIGATE_AND_IDENTIFY);
        Assert.isNotNull(investigateMilestone, 'Investigate and Identify milestone should be retained');
        Assert.areEqual(RECEIVED_DATE_TIME, investigateMilestone.StartDate, 'Investigate and Identify should still start from the received date/time');
        Assert.areEqual(DateTime.newInstance(2026, 10, 12, 17, 0, 0), investigateMilestone.TargetDate, 'Investigate and Identify should still end on working day 10');
    }

    @isTest
    static void testEmergencyToSignificantPriorityChangeWithInspectionCompleted() {
        
        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_EMERGENCY, RECEIVED_DATE_TIME);

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        UthCase.setInspectionCompleted(caseRecord, INSPECTION_DATE_TIME, CaseDecorator.YES);
        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        update caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        // ATF_Case_CompleteCaseMilestones queues CaseMilestoneCompleteQueueable when the inspection date is set. In real use it
        // finishes long before the priority change. Here it would run after it and complete the new Investigate and Identify
        // milestone before its start date is synced, so run the completion now and drop the queued job.
        new CaseMilestoneCompleteService(new List<Id>{ caseRecord.Id }).execute();
        for (AsyncApexJob queuedJob : [SELECT Id FROM AsyncApexJob
                                       WHERE JobType = 'Queueable' AND Status IN ('Queued', 'Holding', 'Preparing')
                                       AND ApexClass.Name LIKE 'CaseMilestoneComplete%']) {
            System.abortJob(queuedJob.Id);
        }
        caseRecord.Priority = CaseDecorator.PRIORITY_SIGNIFICANT;
        Test.startTest();
        for(CaseMilestone milestone : UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).values()) {
            system.debug('Milestone:1 ==>' + milestone);
            system.debug('Milestone: ==>' + milestone.MilestoneType.Name);
        }
        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.bypass(TA_Case_BU_AwaabReasonPriorityChangeReqd.class.getName());
        update caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.clearBypass(TA_Case_BU_AwaabReasonPriorityChangeReqd.class.getName());
        Test.stopTest();
        for(CaseMilestone milestone : UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).values()) {
            system.debug('Milestone:2 ==>' + milestone);
            system.debug('Milestone: ==>' + milestone.MilestoneType.Name);
        }
        CaseMilestone emergencyInvestigateMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_EMERGENCY_INVESTIGATION);
        Assert.isNotNull(emergencyInvestigateMilestone, 'As Inspection date is set, Emergency Investigation milestone should be retained as Milestone is completed');
        Assert.areEqual(true, emergencyInvestigateMilestone.IsCompleted, 'As Inspection date is set, Emergency Investigation milestone should be completed');

        CaseMilestone emergencyWorkMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_EMERGENCY_WORK);
        Assert.isNull(emergencyWorkMilestone, 'Emergency Work milestone should be removed');        

        CaseMilestone investigateMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_INVESTIGATE_AND_IDENTIFY);
        Assert.isNotNull(investigateMilestone, 'Investigate and Identify milestone should be created');
        Assert.areEqual(INSPECTION_DATE_TIME, investigateMilestone.StartDate, 'Investigate and Identify should start from the inspection completed date/time');
        Assert.areEqual(DateTime.newInstance(2026, 10, 15, 17, 0, 0), investigateMilestone.TargetDate, 'Investigate and Identify should end on working day 10 after inspection completed');
        
        Map<String, CaseMilestone> caseMilestonesByName = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id);
        Assert.areEqual(DateTime.newInstance(2026, 10, 6, 17, 0, 0), caseMilestonesByName.get(MILESTONE_PRODUCE_CUSTOMER_REPORT).TargetDate,
            'Produce the Customer Report should end on working day 3 after inspection');
        Assert.areEqual(DateTime.newInstance(2026, 10, 8, 17, 0, 0), caseMilestonesByName.get(MILESTONE_SAFETY_WORKS).TargetDate,
            'Safety Works should end on working day 5 after inspection');
        Assert.areEqual(DateTime.newInstance(2026, 10, 8, 17, 0, 0), caseMilestonesByName.get(MILESTONE_BEGIN_FURTHER_WORKS).TargetDate,
            'Begin or Take Steps to Begin Further Works should end on working day 5 after inspection');
        Assert.areEqual(DateTime.newInstance(2026, 10, 15, 17, 0, 0), caseMilestonesByName.get(MILESTONE_CUSTOMER_CONTACT).TargetDate,
            'Customer Contact should end on working day 10 after inspection');
    }

    @isTest
    static void testSignificantToEmergencyPriorityChangeWithInspectionCompleted() {
        
        Case caseRecord = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME);

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        UthCase.setInspectionCompleted(caseRecord, INSPECTION_DATE_TIME, CaseDecorator.YES);
        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        update caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        caseRecord.Priority = CaseDecorator.PRIORITY_EMERGENCY;
        Test.startTest();
        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.bypass(TA_Case_BU_AwaabReasonPriorityChangeReqd.class.getName());
        update caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.clearBypass(TA_Case_BU_AwaabReasonPriorityChangeReqd.class.getName());
        Test.stopTest();

        CaseMilestone emergencyInvestigateMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_EMERGENCY_INVESTIGATION);
        Assert.isNull(emergencyInvestigateMilestone, 'Emergency Investigation milestone should not be created');

        CaseMilestone emergencyWorkMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_EMERGENCY_WORK);
        Assert.isNull(emergencyWorkMilestone, 'Emergency Work milestone should not be created');        

        CaseMilestone safetyWorksMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_SAFETY_WORKS);
        Assert.isNull(safetyWorksMilestone, 'Safety works milestone should be removed');

        CaseMilestone investigateMilestone = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id).get(MILESTONE_INVESTIGATE_AND_IDENTIFY);
        Assert.areEqual(true,investigateMilestone.IsCompleted, 'Investigate and Identify milestone should be completed');
        Assert.areEqual(INSPECTION_DATE_TIME, investigateMilestone.CompletionDate, 'Investigate and Identify should still end on working day 10 after inspection completed');
        
        Map<String, CaseMilestone> caseMilestonesByName = UthCaseMilestone.getByCaseIdKeyedByMilestoneName(caseRecord.Id);
        Assert.areEqual(DateTime.newInstance(2026, 10, 6, 17, 0, 0), caseMilestonesByName.get(MILESTONE_PRODUCE_CUSTOMER_REPORT).TargetDate,
            'Produce the Customer Report should end on working day 3 after inspection');
        Assert.areEqual(DateTime.newInstance(2026, 10, 8, 17, 0, 0), caseMilestonesByName.get(MILESTONE_BEGIN_FURTHER_WORKS).TargetDate,
            'Begin or Take Steps to Begin Further Works should end on working day 5 after inspection');
        Assert.areEqual(DateTime.newInstance(2026, 10, 15, 17, 0, 0), caseMilestonesByName.get(MILESTONE_CUSTOMER_CONTACT).TargetDate,
            'Customer Contact should end on working day 10 after inspection');
    }

}
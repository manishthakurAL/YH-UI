@isTest
public class ManageAlertRiskAssessmentImplTest {

    private static final DateTime RECEIVED_DATE_TIME = DateTime.newInstance(2026, 9, 28, 10, 0, 0);
    private static final String VULNERABILITIES = RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_CHILDREN_UNDER_5 + ';'
        + RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_PREGNANCY;
    private static final String NO_VULNERABILITIES = RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_NONE;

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

        YH_Property__c property = UthProperty.buildPropertyWithDesignAssumptions(
            PropertyDecorator.AUTHORITY_BARNSLEY,
            PropertyDecorator.HOUSINGPURPOSE_HOUSING_FOR_OLD_PEOPLE,
            PropertyDecorator.AUTHCODE_E08000038,
            PropertyDecorator.RENT_TYPE_INTERMEDIATE_RENT,
            PropertyDecorator.PRODUCT_TYPE_EXTRA_CARE
        );
        insert property;

        YH_Tenancy__c tenancy = UthTenancy.build(property.Id, true, TenancyDecorator.TENANCY_TYPE_SOLO);
        insert tenancy;

        insert UthMember.build(contact.Id, tenancy.Id, MemberDecorator.TYPE_SOLO);

        Case caseRecord = UthCase.buildAwaabsLawHazardCaseWithTenancy(contact.Id, CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME, tenancy.Id);
        caseRecord.Reporter__c = contact.Id;
        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
    }

    private static List<Alert__c> getHouseholdVulnerabilitiesAlerts(Id caseId) {
        return UthAlert.getAllByCaseIdAndSubCategory(caseId, AlertDecorator.SUB_CATEGORY_AWAABS_HOUSEHOLD_VULNERABILITIES);
    }

    // The test user doesn't have the Awaab's Law Hazard case permissions; submitting a risk assessment also updates its case
    private static void bypassCasePermissionChecks() {
        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
    }

    @isTest
    static void testNoAlertWhileRiskAssessmentIsDraft() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        RiskAssessment__c riskAssessment = UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, VULNERABILITIES);

        Test.startTest();
        insert riskAssessment;
        Test.stopTest();

        Assert.areEqual(RiskAssessmentDecorator.STATUS_DRAFT, UthRiskAssessment.getById(riskAssessment.Id).Status__c, 'The risk assessment status should be left as it is');
        Assert.isTrue(getHouseholdVulnerabilitiesAlerts(caseRecord.Id).isEmpty(), 'Only a submitted risk assessment creates an alert');
    }

    @isTest
    static void testAlertCreatedWhenVulnerabilitiesRecorded() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();

        Test.startTest();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, VULNERABILITIES));
        Test.stopTest();

        List<Alert__c> alerts = getHouseholdVulnerabilitiesAlerts(caseRecord.Id);
        Assert.areEqual(1, alerts.size(), 'One household vulnerabilities alert should be created for the case');
        Alert__c alert = alerts[0];
        Assert.areEqual(AlertDecorator.TYPE_TENANCY, alert.Type__c, 'The alert should be a tenancy alert');
        Assert.areEqual(AlertDecorator.CATEGORY_AWAABS_LAW_HAZARD, alert.Category__c, 'The alert should be in the Awaab\'s Law Hazard category');
        Assert.areEqual(caseRecord.Tenancy__c, alert.Tenancy__c, 'The alert should be on the case tenancy');
        Assert.areEqual(RECEIVED_DATE_TIME.date(), alert.StartDate__c, 'The alert should start on the case original received date');
        Assert.isNull(alert.EndDate__c, 'The alert should not have an end date');
        Assert.isTrue(alert.IsActive__c, 'The alert should be active');
        Assert.isTrue(alert.Notes__c.startsWith('On ' + RECEIVED_DATE_TIME.format('dd/MM/yyyy') + ' + ' + caseRecord.CaseNumber
            + ', an Awaab\'s Law case was created for this Household for Excess Cold'), 'Notes should start with the case details: ' + alert.Notes__c);
        Assert.isTrue(alert.Notes__c.contains('Recorded Vulnerabilities:\n'), 'Notes should have the vulnerabilities heading: ' + alert.Notes__c);
        Assert.isTrue(alert.Notes__c.contains('\n\u2022 Children Under 5'), 'Notes should list each vulnerability on its own line: ' + alert.Notes__c);
        Assert.isTrue(alert.Notes__c.contains('\n\u2022 Pregnancy'), 'Notes should list each vulnerability on its own line: ' + alert.Notes__c);
        Assert.isTrue(alert.Notes__c.contains('Staff should use this information to inform appropriate handling of the case and engagement with the household.'),
            'Notes should include the important information');
    }

    @isTest
    static void testAlertMappedToTenancyMembers() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, VULNERABILITIES));
        Alert__c alert = getHouseholdVulnerabilitiesAlerts(caseRecord.Id)[0];
        alert.IsActiveValue__c = true;

        Test.startTest();
        update alert;
        Test.stopTest();

        List<AlertMap__c> alertMaps = UthAlertMap.getAllByAlertId(alert.Id);
        Member__c member = UthMember.getAll()[0];
        YH_Tenancy__c tenancy = UthTenancy.getAll()[0];
        Alert__c savedAlert = getHouseholdVulnerabilitiesAlerts(caseRecord.Id)[0];
        Assert.areEqual(1, alertMaps.size(), 'The alert should be mapped to the active tenancy member');
        AlertMap__c alertMap = alertMaps[0];
        Assert.areEqual(member.Id, alertMap.Member__c, 'The alert map should be for the tenancy member');
        Assert.areEqual(member.Contact__c, alertMap.Contact__c, 'The alert map should be for the member contact');
        Assert.areEqual(caseRecord.Tenancy__c, alertMap.Tenancy__c, 'The alert map should be on the case tenancy');
        Assert.areEqual(tenancy.Property__c, alertMap.Property__c, 'The alert map should be on the tenancy property');
        Assert.areEqual(savedAlert.Notes__c, alertMap.Notes__c, 'The alert map should have the alert notes');
        Assert.areEqual(AlertDecorator.TYPE_TENANCY, alertMap.Type__c, 'The alert map should be for a tenancy alert');
        Assert.areEqual(AlertDecorator.CATEGORY_AWAABS_LAW_HAZARD, alertMap.Category__c, 'The alert map should have the alert category');
        Assert.areEqual(AlertDecorator.SUB_CATEGORY_AWAABS_HOUSEHOLD_VULNERABILITIES, alertMap.SubCategory__c, 'The alert map should have the alert sub category');
        Assert.areEqual(RECEIVED_DATE_TIME.date(), alertMap.StartDate__c, 'The alert map should start with the alert');
        Assert.isTrue(alertMap.IsActive__c, 'The alert map should be active');
    }

    @isTest
    static void testNoAlertWhenNoVulnerabilities() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();

        Test.startTest();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, NO_VULNERABILITIES));
        Test.stopTest();

        Assert.isTrue(getHouseholdVulnerabilitiesAlerts(caseRecord.Id).isEmpty(), 'No alert should be created when there are no vulnerabilities');
    }

    @isTest
    static void testLaterRiskAssessmentWithNoVulnerabilitiesEndsAlert() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, VULNERABILITIES));
        Date dateCompleted = Date.today();
        RiskAssessment__c riskAssessment = UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, NO_VULNERABILITIES);
        riskAssessment.Dateriskassessmentcompleted__c = dateCompleted;

        Test.startTest();
        UthRiskAssessment.insertDraftAndSubmit(riskAssessment);
        Test.stopTest();

        List<Alert__c> alerts = getHouseholdVulnerabilitiesAlerts(caseRecord.Id);
        Assert.areEqual(1, alerts.size(), 'The existing alert should be updated, not a new one created');
        Assert.areEqual(dateCompleted, alerts[0].EndDate__c, 'The alert should end on the latest risk assessment date completed');
        Assert.isTrue(alerts[0].Notes__c.contains('Recorded Vulnerabilities:\n\u2022 None\n'), 'Notes should be regenerated from the latest risk assessment: ' + alerts[0].Notes__c);
    }

    @isTest
    static void testLaterRiskAssessmentWithNoVulnerabilitiesAndNoDateCompletedEndsAlertToday() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, VULNERABILITIES));

        Test.startTest();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, NO_VULNERABILITIES));
        Test.stopTest();

        Assert.areEqual(Date.today(), getHouseholdVulnerabilitiesAlerts(caseRecord.Id)[0].EndDate__c,
            'Without a date completed the alert should end today');
    }

    @isTest
    static void testLaterRiskAssessmentWithVulnerabilitiesReactivatesEndedAlert() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, VULNERABILITIES));
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, NO_VULNERABILITIES));

        Test.startTest();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_CARDIOVASCULAR_CONDITION));
        Test.stopTest();

        List<Alert__c> alerts = getHouseholdVulnerabilitiesAlerts(caseRecord.Id);
        Assert.areEqual(1, alerts.size(), 'There should still be one alert for the case');
        Assert.isNull(alerts[0].EndDate__c, 'The end date should be cleared');
        Assert.isTrue(alerts[0].Notes__c.contains('Recorded Vulnerabilities:\n\u2022 ' + RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_CARDIOVASCULAR_CONDITION + '\n'), 'Notes should list the latest vulnerabilities: ' + alerts[0].Notes__c);
    }

    @isTest
    static void testLaterRiskAssessmentCreatesAlertWhenNoneExists() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, NO_VULNERABILITIES));

        Test.startTest();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, VULNERABILITIES));
        Test.stopTest();

        Assert.areEqual(1, getHouseholdVulnerabilitiesAlerts(caseRecord.Id).size(), 'The alert should be created by the later risk assessment');
    }

    @isTest
    static void testDraftRiskAssessmentCreatesAlertWhenSubmitted() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        RiskAssessment__c riskAssessment = UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, VULNERABILITIES);
        insert riskAssessment;
        Assert.isTrue(getHouseholdVulnerabilitiesAlerts(caseRecord.Id).isEmpty(), 'A draft risk assessment should not create an alert');

        Test.startTest();
        UthRiskAssessment.submit(new List<RiskAssessment__c>{ riskAssessment });
        Test.stopTest();

        Assert.areEqual(1, getHouseholdVulnerabilitiesAlerts(caseRecord.Id).size(), 'Submitting should create the alert');
    }

    @isTest
    static void testNoAlertForNonHazardCase() {
        bypassCasePermissionChecks();
        Case hazardCase = UthCase.getAwaabsLawHazardCase();
        Case tenancyCase = UthCase.buildTenancyCase(UthContact.getAll()[0].Id);
        tenancyCase.Tenancy__c = hazardCase.Tenancy__c;
        insert tenancyCase;

        Test.startTest();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(tenancyCase.Id, VULNERABILITIES));
        Test.stopTest();

        Assert.isTrue(getHouseholdVulnerabilitiesAlerts(tenancyCase.Id).isEmpty(), 'Only hazard cases get a household vulnerabilities alert');
    }

    @isTest
    static void testNoAlertWhenCaseHasNoTenancy() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        caseRecord.Tenancy__c = null;
        update caseRecord;

        Test.startTest();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, VULNERABILITIES));
        Test.stopTest();

        Assert.isTrue(getHouseholdVulnerabilitiesAlerts(caseRecord.Id).isEmpty(), 'No alert can be created without a tenancy');
    }

    @isTest
    static void testBulkRiskAssessmentsCreateOneAlertPerCase() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        Case secondCase = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME);
        secondCase.Tenancy__c = caseRecord.Tenancy__c;
        insert secondCase;

        Test.startTest();
        UthRiskAssessment.insertDraftAndSubmit(new List<RiskAssessment__c>{
            UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, VULNERABILITIES),
            UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, VULNERABILITIES),
            UthRiskAssessment.buildExcessColdHeatingNotWorking(secondCase.Id, VULNERABILITIES)
        });
        Test.stopTest();

        Assert.areEqual(1, getHouseholdVulnerabilitiesAlerts(caseRecord.Id).size(), 'Two risk assessments on one case should give one alert');
        Assert.areEqual(1, getHouseholdVulnerabilitiesAlerts(secondCase.Id).size(), 'Each case should get its own alert');
    }

    @isTest
    static void testNonAdminUpdatesAlertCreatedByAnotherUser() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        UthRiskAssessment.insertDraftAndSubmit(UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, VULNERABILITIES));
        RiskAssessment__c draftRiskAssessment = UthRiskAssessment.buildExcessColdHeatingNotWorking(caseRecord.Id, NO_VULNERABILITIES);
        insert draftRiskAssessment;
        RiskAssessment__c oldRiskAssessment = UthRiskAssessment.getById(draftRiskAssessment.Id);
        RiskAssessment__c submittedRiskAssessment = UthRiskAssessment.getById(draftRiskAssessment.Id);
        submittedRiskAssessment.Status__c = RiskAssessmentDecorator.STATUS_SUBMITTED;
        submittedRiskAssessment.HouseholdVulnerabilitiesReported__c = RiskAssessmentDecorator.HH_VULNERABILITIES_REPORTED_NONE;
        Id nonAdminUserId;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            nonAdminUserId = UthUser.createNonAdminUser(UserDecorator.ROLE_CUSTOMER_EXPERIENCE_ADVISOR, UserDecorator.PROFILE_CUSTOMER_SUCCESS);
        }

        Test.startTest();
        System.runAs(new User(Id = nonAdminUserId)) {
            new ManageAlertRiskAssessmentImpl().setUpAlerts(
                new List<RiskAssessment__c>{ submittedRiskAssessment },
                new List<RiskAssessment__c>{ oldRiskAssessment }
            );
        }
        Test.stopTest();

        Assert.areEqual(Date.today(), getHouseholdVulnerabilitiesAlerts(caseRecord.Id)[0].EndDate__c,
            'A user without access to the alert should still be able to end it');
    }
}
@isTest
public class AwaabsHazardCaseServiceTest {

    private static final DateTime RECEIVED_DATE_TIME = DateTime.newInstance(2026, 9, 28, 10, 0, 0);
    private static final String VULNERABILITIES = RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_CHILDREN_UNDER_5 + ';'
        + RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_PREGNANCY;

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

        Case caseRecord = UthCase.buildAwaabsLawHazardCase(contact.Id, CaseDecorator.PRIORITY_SIGNIFICANT, RECEIVED_DATE_TIME);
        caseRecord.Tenancy__c = tenancy.Id;
        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());

        insertActivePriorityMatrix();
    }

    private static void insertActivePriorityMatrix() {
        RiskPriorityMatrix__c matrix = UthRiskPriorityMatrix.buildECHeatingNotWorking(
            RiskPriorityMatrixDecorator.HAZARD_TYPE_EXCESS_COLD,
            RiskPriorityMatrixDecorator.HAZARD_SUB_TYPE_EC_HEATING_NOW_WORKING,
            RiskPriorityMatrixDecorator.STATUS_DRAFT,
            RiskPriorityMatrixDecorator.ISSUE_NEWLY_IDENTIFIED_YES,
            RiskPriorityMatrixDecorator.PREVIOUSLY_REPORTED_YES,
            RiskPriorityMatrixDecorator.HH_VULNERABILITIES_REPORTED_ONE_OR_MORE,
            RiskPriorityMatrixDecorator.CUSTOMER_IMPACT_RATING_5_VERY_HIGH,
            RiskPriorityMatrixDecorator.SLEEPING_ARRANGEMENT_IMPACTED_YES,
            RiskPriorityMatrixDecorator.ALTERNATIVE_HEATING_AVAILABLE_NO,
            RiskPriorityMatrixDecorator.KEY_AREAS_CAN_BE_HEATED_NO,
            RiskPriorityMatrixDecorator.PRIORITY_TO_BE_ASSIGENED_SIGNIFICANT
        );
        insert matrix;
        matrix.Status__c = RiskPriorityMatrixDecorator.STATUS_ACTIVE;
        update matrix;
    }

    private static void submitRiskAssessment(Id caseId) {
        RiskAssessment__c riskAssessment = UthRiskAssessment.buildECHeatingNotWorking(
            caseId,
            false,
            RiskAssessmentDecorator.HAZARD_TYPE_EXCESS_COLD,
            RiskAssessmentDecorator.SUB_TYPE_HEATING_NOT_WORKING,
            RiskAssessmentDecorator.STATUS_DRAFT,
            RiskAssessmentDecorator.ISSUE_NEWLY_IDENTIFIED_YES,
            RiskAssessmentDecorator.PREVIOUSLY_REPORTED_YES,
            VULNERABILITIES,
            RiskAssessmentDecorator.CUSTOMER_IMPACT_RATING_5_VERY_HIGH,
            RiskAssessmentDecorator.SLEEPING_ARRANGEMENT_IMPACTED_YES,
            RiskAssessmentDecorator.ALTERNATIVE_HEATING_AVAILABLE_NO,
            RiskAssessmentDecorator.KEY_AREAS_CAN_BE_HEATED_NO
        );
        riskAssessment.HazardConditionsPresent__c = RiskAssessmentDecorator.CONDITION_HEATING_NOT_WORKING;
        UthRiskAssessment.insertDraftAndSubmit(riskAssessment);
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
    static void testClosingCaseEndsActiveAlert() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        submitRiskAssessment(caseRecord.Id);
        Date closedDate = Date.today();

        Test.startTest();
        new AwaabsHazardCaseService(new Map<Id, Date>{ caseRecord.Id => closedDate }).endHouseholdVulnerabilitiesAlerts();
        Test.stopTest();

        Assert.areEqual(closedDate, getHouseholdVulnerabilitiesAlerts(caseRecord.Id)[0].EndDate__c, 'The alert should end on the case closed date');
    }

    @isTest
    static void testClosingCaseKeepsExistingEndDate() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        submitRiskAssessment(caseRecord.Id);
        Alert__c alert = getHouseholdVulnerabilitiesAlerts(caseRecord.Id)[0];
        Date existingEndDate = Date.today().addDays(5);
        alert.EndDate__c = existingEndDate;
        update alert;
        Date closedDate = Date.today();

        Test.startTest();
        new AwaabsHazardCaseService(new Map<Id, Date>{ caseRecord.Id => closedDate }).endHouseholdVulnerabilitiesAlerts();
        Test.stopTest();

        Assert.areEqual(existingEndDate, getHouseholdVulnerabilitiesAlerts(caseRecord.Id)[0].EndDate__c, 'Closing the case should not overwrite an existing end date');
    }

    @isTest
    static void testNoClosedCasesLeavesAlertsUnchanged() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        submitRiskAssessment(caseRecord.Id);

        Test.startTest();
        new AwaabsHazardCaseService(new Map<Id, Date>()).endHouseholdVulnerabilitiesAlerts();
        Test.stopTest();

        Assert.isNull(getHouseholdVulnerabilitiesAlerts(caseRecord.Id)[0].EndDate__c, 'Without closed cases no alert should be ended');
    }

    @isTest
    static void testNonAdminEndsAlertCreatedByAnotherUser() {
        bypassCasePermissionChecks();
        Case caseRecord = UthCase.getAwaabsLawHazardCase();
        submitRiskAssessment(caseRecord.Id);
        Id nonAdminUserId;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            nonAdminUserId = UthUser.createNonAdminUser(UserDecorator.ROLE_CUSTOMER_EXPERIENCE_ADVISOR, UserDecorator.PROFILE_CUSTOMER_SUCCESS);
        }
        Date closedDate = Date.today();

        Test.startTest();
        System.runAs(new User(Id = nonAdminUserId)) {
            new AwaabsHazardCaseService(new Map<Id, Date>{ caseRecord.Id => closedDate }).endHouseholdVulnerabilitiesAlerts();
        }
        Test.stopTest();

        Assert.areEqual(closedDate, getHouseholdVulnerabilitiesAlerts(caseRecord.Id)[0].EndDate__c,
            'A user without access to the alert should still be able to end it when the case closes');
    }
}
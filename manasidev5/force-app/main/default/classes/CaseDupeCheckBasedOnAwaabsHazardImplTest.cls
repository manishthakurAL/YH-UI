@isTest
public with sharing class CaseDupeCheckBasedOnAwaabsHazardImplTest {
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

        YH_Property__c property = uthProperty.insertPropertyWithDesignAssumptions(
            PropertyDecorator.AUTHORITY_BARNSLEY,
            PropertyDecorator.HOUSINGPURPOSE_HOUSING_FOR_OLD_PEOPLE,
            PropertyDecorator.AUTHCODE_E08000038,
            PropertyDecorator.RENT_TYPE_INTERMEDIATE_RENT,
            PropertyDecorator.PRODUCT_TYPE_EXTRA_CARE
        );
        YH_Tenancy__c tenancy = UthTenancy.create(property.Id, true, TenancyDecorator.TENANCY_TYPE_JOINT);
        Member__c member = UthMember.create(contact.Id, tenancy.Id, MemberDecorator.TYPE_SOLO);

        List<Case> caseList = new List<Case>{
            UthCase.buildAwaabsLawHazardCase(contact.Id, CaseDecorator.PRIORITY_SIGNIFICANT, CaseDecorator.CASE_TYPE_EXCESS_COLD, 
                    CaseDecorator.CASE_INITIAL_HAZARD_LOCATION_PLAYGROUNDS, '123 Test St','London','AB12 3CD'),
            UthCase.buildAwaabsLawHazardCase(contact.Id, CaseDecorator.PRIORITY_SIGNIFICANT, CaseDecorator.CASE_TYPE_FALLS,
                    CaseDecorator.CASE_INITIAL_HAZARD_LOCATION_PLAYGROUNDS, '123 Test St','London','AB12 3CD'),
            UthCase.buildAwaabsLawHazardCase(contact.Id, CaseDecorator.PRIORITY_SIGNIFICANT, CaseDecorator.CASE_TYPE_EXCESS_COLD,
                    CaseDecorator.CASE_INITIAL_HAZARD_LOCATION_PLAYGROUNDS, '15 Drive','Shenfield','SN12 3FN'),
            UthCase.buildAwaabsLawHazardCaseWithProperty(contact.Id, CaseDecorator.PRIORITY_SIGNIFICANT, CaseDecorator.CASE_TYPE_EXCESS_COLD,
                    CaseDecorator.CASE_INITIAL_HAZARD_LOCATION_PLAYGROUNDS, property.Id),
            UthCase.buildAwaabsLawHazardCaseWithTenancy(contact.Id, CaseDecorator.PRIORITY_SIGNIFICANT, CaseDecorator.CASE_TYPE_EXCESS_COLD,
                    CaseDecorator.CASE_INITIAL_HAZARD_LOCATION_WITHIN_HOME_OR_PVT_GARDERN, tenancy.Id)
        };
        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        insert caseList;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.clearBypass(TA_Case_BU_ValidateUserPermissions.class.getName());
    }

    @isTest 
    public static void testDupeBasedOnAddressAndTenancyAndProperty(){
        List<Hazard__c> hazardList = UthHazard.getAll();
        System.assertEquals(5, hazardList.size(), 'Number of Hazard records');
        List<Case> casesBeforeTest = UthCase.getAll();

        List<Case> caseList = new List<Case>{
            UthCase.buildAwaabsLawHazardCase(null, CaseDecorator.PRIORITY_SIGNIFICANT, CaseDecorator.CASE_TYPE_EXCESS_COLD, 
                    CaseDecorator.CASE_INITIAL_HAZARD_LOCATION_PLAYGROUNDS, '123 Test St','London','AB12 3CD'),
            UthCase.buildAwaabsLawHazardCase(null, CaseDecorator.PRIORITY_SIGNIFICANT, CaseDecorator.CASE_TYPE_FALLS,
                    CaseDecorator.CASE_INITIAL_HAZARD_LOCATION_PLAYGROUNDS, '15 Drive','Shenfield','SN12 3FN'),
            UthCase.buildAwaabsLawHazardCase(null, CaseDecorator.PRIORITY_SIGNIFICANT, CaseDecorator.CASE_TYPE_EXCESS_COLD,
                    CaseDecorator.CASE_INITIAL_HAZARD_LOCATION_PLAYGROUNDS, '66 Lee Avenue','Bharmingam','BH34 5RD'),
            UthCase.buildAwaabsLawHazardCaseWithProperty(null, CaseDecorator.PRIORITY_SIGNIFICANT, CaseDecorator.CASE_TYPE_EXCESS_COLD,
                    CaseDecorator.CASE_INITIAL_HAZARD_LOCATION_PLAYGROUNDS, UthProperty.getAll()[0].Id),
            UthCase.buildAwaabsLawHazardCaseWithTenancy(null, CaseDecorator.PRIORITY_SIGNIFICANT, CaseDecorator.CASE_TYPE_EXCESS_COLD,
                    CaseDecorator.CASE_INITIAL_HAZARD_LOCATION_WITHIN_HOME_OR_PVT_GARDERN, UthTenancy.getAll()[0].Id)
        };
        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
        insert caseList;

        Test.startTest();
        Map<Id, List<Case>> duplicateCaseMap = new CaseDupeCheckBasedOnAwaabsHazardImpl().getDuplicate(caseList, 
                CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD, CaseDecorator.CASE_TYPE_EXCESS_COLD);
        Test.stopTest();

        System.assertEquals(1, duplicateCaseMap.get(caseList[0].Id).size(), 'Incorrect number of dupe cases');
        System.assertEquals(casesBeforeTest[0].Id, duplicateCaseMap.get(caseList[0].Id)[0].Id, 'Duplicate Case is incorrect');
        
        System.assertEquals(0, duplicateCaseMap.get(caseList[1].Id).size(), 'Incorrect number of dupe cases');
        
        System.assertEquals(0, duplicateCaseMap.get(caseList[2].Id).size(), 'Incorrect number of dupe cases');
        
        System.assertEquals(2, duplicateCaseMap.get(caseList[3].Id).size(), 'Incorrect number of dupe cases');
        System.assertEquals(true, casesBeforeTest[3].Id == duplicateCaseMap.get(caseList[3].Id)[0].Id ||
                                    casesBeforeTest[3].Id == duplicateCaseMap.get(caseList[3].Id)[1].Id, 
                    'Expected duplicate Case not found');

        System.assertEquals(2, duplicateCaseMap.get(caseList[4].Id).size(), 'Incorrect number of dupe cases');
        System.assertEquals(true, casesBeforeTest[4].Id == duplicateCaseMap.get(caseList[4].Id)[0].Id ||
                                    casesBeforeTest[4].Id == duplicateCaseMap.get(caseList[4].Id)[1].Id, 
                    'Expected duplicate Case not found');
    }
}
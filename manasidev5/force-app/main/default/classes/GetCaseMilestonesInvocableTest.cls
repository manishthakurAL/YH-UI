@isTest
private class GetCaseMilestonesInvocableTest {

    private static final DateTime RECEIVED_DATE_TIME = DateTime.newInstance(2026, 9, 28, 10, 0, 0);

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

    @isTest
    static void testInvocableMethod() {
        
        Case caseRecord1 = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_EMERGENCY, RECEIVED_DATE_TIME);
        Case caseRecord2 = UthCase.buildAwaabsLawHazardCase(UthContact.getAll()[0].Id, CaseDecorator.PRIORITY_SLIGHT, RECEIVED_DATE_TIME);

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        insert caseRecord1;
        insert caseRecord2;
        MetadataTriggerHandler.clearBypass(TA_Case_BI_ValidateUserPermissions.class.getName());

        GetCaseMilestonesInvocable.Request req = new GetCaseMilestonesInvocable.Request();
        req.caseId = caseRecord1.Id;
        GetCaseMilestonesInvocable.Request req2 = new GetCaseMilestonesInvocable.Request();
        req2.caseId = caseRecord2.Id;
        List<GetCaseMilestonesInvocable.CaseMilestoneInfoResult> results;
        Test.startTest();
        results = GetCaseMilestonesInvocable.getCaseMilestones(new List<GetCaseMilestonesInvocable.Request>{req, req2});
        Test.stopTest();
        
        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(2, results.size(), 'Should return one result per request');
        System.assertEquals(2, results[0].caseMilestones.size(), 'Case 1 milestones size should be 2');
        System.assertEquals(0, results[1].caseMilestones.size(), 'Case 2 milestones size should be 0');
    }
}
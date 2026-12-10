@isTest
public class TA_Case_AU_EndAwaabsHazardAlertTest {

    private static Case buildCaseWithCloseState(Id caseId, Boolean isClosed, DateTime closedDate) {
        Map<String, Object> fields = new Map<String, Object>{
            'attributes' => new Map<String, Object>{ 'type' => 'Case' },
            'Id' => caseId,
            'RecordTypeId' => CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD,
            'IsClosed' => isClosed,
            'ClosedDate' => closedDate
        };
        return (Case) JSON.deserialize(JSON.serialize(fields), Case.class);
    }

    @isTest
    static void testAfterUpdateEndsAlertsForClosedHazardCases() {
        Id caseId = UthCase.getFakeCaseId();

        Test.startTest();
        new TA_Case_AU_EndAwaabsHazardAlert().afterUpdate(
            new List<Case>{ buildCaseWithCloseState(caseId, true, DateTime.now()) },
            new List<Case>{ buildCaseWithCloseState(caseId, false, null) }
        );
        Test.stopTest();

        Assert.isTrue(UthAlert.getAllByCaseIdAndSubCategory(caseId, AlertDecorator.SUB_CATEGORY_AWAABS_HOUSEHOLD_VULNERABILITIES).isEmpty(),
            'There are no alerts to end for the case');
    }
}
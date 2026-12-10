@IsTest
private class DiagnosticToolControllerTest {

    private static DTSor buildSor(String code) {
        DTSor sor = new DTSor();
        sor.sorCode = code;
        sor.sorDescription = 'Description ' + code;
        return sor;
    }

    @IsTest
    static void testHandleSors_RegisteredHandlerCompletes() {
        Exception thrown;

        Test.startTest();
            try {
                DiagnosticToolController.handleSors(
                    'DTSorResultHandlerReturnToFlowImpl',
                    new List<DTSor>{ buildSor('631321'), buildSor('631322') }
                );
            } catch (Exception e) {
                thrown = e;
            }
        Test.stopTest();

        System.assertEquals(null, thrown, 'The return-to-flow handler should accept the SORs without error');
    }

    @IsTest
    static void testHandleSors_BlankHandlerThrows() {
        AuraHandledException thrown;

        Test.startTest();
            try {
                DiagnosticToolController.handleSors(null, new List<DTSor>());
            } catch (AuraHandledException e) {
                thrown = e;
            }
        Test.stopTest();

        System.assertNotEquals(null, thrown, 'A blank handler name must be rejected');
    }
}
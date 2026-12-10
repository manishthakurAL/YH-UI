@IsTest
private class DTIntegrationPicklistTest {

    private static final String FLOW_HANDLER = 'DTSorResultHandlerReturnToFlowImpl';

    @IsTest
    static void testGetDefaultValue_IsNone() {
        VisualEditor.DataRow row = new DTIntegrationPicklist().getDefaultValue();

        System.assertEquals(DTIntegrationPicklist.NONE_VALUE, row.getValue(),
            'Default option should be the None value so the tool behaves as before unless configured');
        System.assertEquals(DTIntegrationPicklist.NONE_LABEL, row.getLabel(),
            'Default option should be labelled None');
    }

    @IsTest
    static void testGetValues_ListsNoneAndRegisteredHandlers() {
        VisualEditor.DynamicPickListRows rows = new DTIntegrationPicklist().getValues();

        System.assertEquals(DTIntegrationPicklist.NONE_VALUE, rows.get(0).getValue(),
            'None should always be the first option');

        Boolean foundFlowOption = false;
        for (VisualEditor.DataRow row : rows.getDataRows()) {
            if (row.getValue() == FLOW_HANDLER) {
                foundFlowOption = true;
                System.assertEquals('Integrate with Flow', row.getLabel(),
                    'The flow handler should be presented as Integrate with Flow');
            }
        }
        System.assertEquals(true, foundFlowOption,
            'The handler registered in LWCPicklistInterfaceConcreteClass__mdt should be offered as an option');
    }

    @IsTest
    static void testBuildRows_UsesHandlerLabelAsLabelAndClassNameAsValue() {
        VisualEditor.DynamicPickListRows rows = DTIntegrationPicklist.buildRows(
            DTIntegrationPicklist.buildHandlerMap(new List<String>{ FLOW_HANDLER })
        );

        System.assertEquals(2, rows.size(), 'Expected the None row plus one handler row');
        System.assertEquals(FLOW_HANDLER, rows.get(1).getValue(), 'Value should be the concrete class name');
        System.assertEquals('Integrate with Flow', rows.get(1).getLabel(), 'Label should come from getLabel()');
        System.assertEquals(DTSorResultHandlerReturnToFlowImpl.LABEL, rows.get(1).getLabel(), 'Label should come from getLabel()');
    }

    @IsTest
    static void testGetDtSorHandler_OnlyReturnsRegisteredHandlers() {
        System.assertEquals(true, DTIntegrationPicklist.getDtSorHandler(FLOW_HANDLER) instanceof DTSorResultHandlerReturnToFlowImpl,
            'A registered handler should be resolved');
        System.assertEquals(null, DTIntegrationPicklist.getDtSorHandler(DTIntegrationPicklist.NONE_VALUE),
            'None is not a handler');
        System.assertEquals(null, DTIntegrationPicklist.getDtSorHandler(null),
            'A null option should not resolve to a handler');
    }
}
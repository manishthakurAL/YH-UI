public with sharing class DTIntegrationPicklist extends VisualEditor.DynamicPickList {
    @testVisible
    private static final String NONE_VALUE = 'None';
    @testVisible
    private static final String NONE_LABEL = 'None';

    private static Map<String, IDTSorResultHandler> dtSorResultHandlerByValue {
        get {
            if (dtSorResultHandlerByValue == null) {
                dtSorResultHandlerByValue = buildHandlerMap(getRegisteredClassNames());
            }
            return dtSorResultHandlerByValue;
        }
        set;
    }

    public override VisualEditor.DataRow getDefaultValue() {
        return new VisualEditor.DataRow(NONE_LABEL, NONE_VALUE);
    }

    public override VisualEditor.DynamicPickListRows getValues() {
        return buildRows(dtSorResultHandlerByValue);
    }

    public static IDTSorResultHandler getDtSorHandler(String optionValue) {
        return dtSorResultHandlerByValue.get(optionValue);
    }

    @TestVisible
    private static VisualEditor.DynamicPickListRows buildRows(Map<String, IDTSorResultHandler> handlerByValue) {
        VisualEditor.DynamicPickListRows valueList = new VisualEditor.DynamicPickListRows();
        valueList.addRow(new VisualEditor.DataRow(NONE_LABEL, NONE_VALUE));
        for (String optionValue : handlerByValue.keySet()) {
            valueList.addRow(new VisualEditor.DataRow(handlerByValue.get(optionValue).getLabel(), optionValue));
        }
        return valueList;
    }

    @TestVisible
    private static Map<String, IDTSorResultHandler> buildHandlerMap(List<String> classNames) {
        Map<String, IDTSorResultHandler> handlerByValue = new Map<String, IDTSorResultHandler>();
        for (String className : classNames) {
            Type classType = Type.forName(className);
            if (classType != null) {
                Object instance = classType.newInstance();
                if (instance instanceof IDTSorResultHandler) {
                    handlerByValue.put(className, (IDTSorResultHandler) instance);
                }
            }
        }
        return handlerByValue;
    }

    private static List<String> getRegisteredClassNames() {
        List<String> classNames = new List<String>();
        String interfaceName = IDTSorResultHandler.class.getName();
        for (LWCPicklistInterfaceConcreteClass__mdt concrete : [
            SELECT DeveloperName
            FROM LWCPicklistInterfaceConcreteClass__mdt
            WHERE LWCPiclistInterfaceClass__r.DeveloperName = :interfaceName
            ORDER BY DeveloperName
        ]) {
            classNames.add(concrete.DeveloperName);
        }
        return classNames;
    }
}
public with sharing class DTSorResultHandlerReturnToFlowImpl implements IDTSorResultHandler {

    public static final String LABEL = 'Integrate with Flow';

    public String getLabel() {
        return LABEL;
    }

    // Flow outputs can only be set client-side, so the LWC returns the SORs via FlowAttributeChangeEvent.
    public void handle(List<DTSor> sors) {
    }
}
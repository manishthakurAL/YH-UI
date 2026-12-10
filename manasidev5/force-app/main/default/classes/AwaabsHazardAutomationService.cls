public with sharing class AwaabsHazardAutomationService {

    private List<case> caseList;

    public AwaabsHazardAutomationService(List<case> caseList) {
        this.caseList = caseList;
    }

    public void process(){
        for(Case cRec : this.caseList) {
            if(cRec.Status == Casedecorator.STATUS_NEW){
                if(cRec.Priority == Casedecorator.PRIORITY_EMERGENCY || cRec.Priority == Casedecorator.PRIORITY_SIGNIFICANT){
                    evaluateActionStage(cRec);
                }else if(cRec.Priority == Casedecorator.PRIORITY_SLIGHT){
                    evaluateAutoClosure(cRec);
                }
            }
        }
    }

    private void evaluateActionStage(Case cRec) {

        Boolean reqFieldsPopulated = (isFieldPopulated(cRec, CaseDecorator.CASE_FIELD_ORCHARD_JOBNUMBER) &&
                                        isFieldPopulated(cRec, CaseDecorator.CASE_FIELD_APPOINTMENT_WITHIN_TIMEFRAMES));

        if(cRec.AppointmentWithinTimeframes__c == CaseDecorator.NO){
            reqFieldsPopulated = (reqFieldsPopulated &&
                                    isFieldPopulated(cRec, CaseDecorator.CASE_FIELD_MISSED_TIMEFRAME_REASON));
        }

        if(reqFieldsPopulated){
            cRec.Status = CaseDecorator.CASE_STATUS_AWAAB_ACTION;
        }
    }

    private void evaluateAutoClosure(Case cRec){

        Boolean shouldAutoClose = false;

        if(cRec.OrchardJobRequired__c == CaseDecorator.YES){
            shouldAutoClose = isFieldPopulated(cRec, CaseDecorator.CASE_FIELD_ORCHARD_JOBNUMBER);
        } else if(cRec.OrchardJobRequired__c == CaseDecorator.NO){
            shouldAutoClose = isFieldPopulated(cRec, CaseDecorator.CASE_FIELD_REASON_NO_JOB_REQUIRED);
        }

        if(shouldAutoClose){
            cRec.Status = CaseDecorator.STATUS_STAGE_CLOSED;
            cRec.ClosureReason__c = CaseDecorator.CASE_CLOSURE_REASON_SLIGHT_PRIORITY_RA;
            cRec.CaseOutcome__c = CaseDecorator.CASE_OUTCOME_HAZARD_EXEMPT;
        }
    }

    private static Boolean isFieldPopulated(SObject record, String fieldApiName) {
        Boolean isFieldPopulated = true;

        Object value = record.get(fieldApiName);

        if(value == null) {
            isFieldPopulated = false;
        } else if(value instanceof String) {
            isFieldPopulated = !String.isBlank((String)value);
        }

        return isFieldPopulated;
    }      
    
}
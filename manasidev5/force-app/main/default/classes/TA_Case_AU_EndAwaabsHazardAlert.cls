public with sharing class TA_Case_AU_EndAwaabsHazardAlert implements TriggerAction.AfterUpdate {

    public void afterUpdate(List<Case> newList, List<Case> oldList){
        Map<Id, Case> oldMap = new Map<Id, Case>(oldList);
        Map<Id, Date> closedDateByCaseId = new Map<Id, Date>();
        for (Case caseRecord : newList) {
            if (caseRecord.RecordTypeId == CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD
                    && caseRecord.IsClosed && !oldMap.get(caseRecord.Id).IsClosed) {
                closedDateByCaseId.put(caseRecord.Id, caseRecord.ClosedDate != null ? caseRecord.ClosedDate.date() : Date.today());
            }
        }

        if (!closedDateByCaseId.isEmpty()) {
            new AwaabsHazardCaseService(closedDateByCaseId).endHouseholdVulnerabilitiesAlerts();
        }
    }
}
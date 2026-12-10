public with sharing class CaseDupeCheckerBasedOnOpenAndClosedImpl implements ICaseDuplicateChecker{
    public Map<Id, List<Case>> getDuplicate(List<Case> caseRecords, Id recordTypeId, String caseType){
        Map<Id, List<Case>> duplicateCaseListByCaseId = new Map<Id, List<Case>>();
        Map<Id, List<Id>> caseIdsByContactIdMap = new Map<Id, List<Id>>();

        Integer CaseClosedDays;        
        if (recordTypeId == CaseDecorator.RECORD_TYPE_ID_GENERAL_ENQUIRY) {
            CaseClosedDays = CaseDecorator.DAYS_CASE_CLOSED_7;
        } else {
            CaseClosedDays = CaseDecorator.DAYS_CASE_CLOSED_90;
        }

        Date calendarDays = Date.today().addDays(-CaseClosedDays);
        
        for(Case caseRecord : caseRecords){
            if(caseRecord.ContactId != null){
                if(caseIdsByContactIdMap.containsKey(caseRecord.ContactId)){
                    caseIdsByContactIdMap.get(caseRecord.ContactId).add(caseRecord?.Id);
                } else {
                    caseIdsByContactIdMap.put(caseRecord.ContactId, new List<Id>{caseRecord?.Id});
                }
            }
            
            if(!duplicateCaseListByCaseId.containsKey(caseRecord?.Id)){
                duplicateCaseListByCaseId.put(caseRecord?.Id, new List<Case>());
            }
        }

        if(!caseIdsByContactIdMap.isEmpty()){
            for(Case caseDupeRec : [SELECT Id, ContactId, CaseNumberUrl__c, CaseNumber, RecordType__c, CreatedDate, CaseType__c, Status, OriginalReceivedDateTime__c, IsClosed,
                        Complaint_Type__c, BusinessArea__c, Description
                                    FROM Case
                                    WHERE RecordTypeId =: recordTypeId
                                        AND CaseType__c =: caseType
                                        AND (
                                            IsClosed = false OR
                                            (IsClosed = true AND ClosedDate >= :calendarDays)
                                        )
                                        AND ContactId IN: caseIdsByContactIdMap.keySet()
                                        Order by Isclosed asc, createddate desc]){
                
                for(Id caseId : caseIdsByContactIdMap.get(caseDupeRec.ContactId)){
                    if(caseId != caseDupeRec.Id){
                        duplicateCaseListByCaseId.get(caseId).add(caseDupeRec);
                    }
                }              
            }
        }

        return duplicateCaseListByCaseId;
    }

}
public inherited sharing class CaseBreachASBCategoryMappingService {
    
    private List<Case> caseList;
    private List<CaseIssueMapping__mdt> mdtRecordList {
        get {
            if (this.mdtRecordList == null) {
                this.mdtRecordList = [SELECT Id, IssueName__c, Category__c FROM CaseIssueMapping__mdt];
            }
            return this.mdtRecordList;
        }
        set;
    }

    private Map<String, String> issueToCategoryMap {
        get {
            if (this.issueToCategoryMap == null) {
                this.issueToCategoryMap = new Map<String, String>();
                for (CaseIssueMapping__mdt mdtRec : this.mdtRecordList) {
                    String key = mdtRec.IssueName__c;
                    String value = mdtRec.Category__c;
                    this.issueToCategoryMap.put(key, value); 
                }
            }
            return this.issueToCategoryMap;
        }
        set;
    }

    public CaseBreachASBCategoryMappingService(List<Case> caseList) {
        this.caseList = caseList;
    }

    public void execute() {
        for (Case cRec : this.caseList) {
            setIssueCategory(cRec);
        }
    }

    private void setIssueCategory(Case cRec) {
        if (String.isBlank(cRec.Issue__c)) {
            cRec.Category__c = null;
        } 
        else {
            Set<String> categories = new Set<String>();
            List<String> issues = cRec.Issue__c.split(';');

            for (String issue : issues) {
                String category = issueToCategoryMap.get(issue);

                if (category != null) {
                    categories.add(category);
                }
            }
            if (categories.size() == 1) {
                cRec.Category__c = categories.iterator().next();
            }
            else {
                cRec.Category__c = CaseDecorator.CASE_CATEGORY_BREACH_ASB;
            }
        }
    }
}
public inherited sharing class CaseDupeCheckBasedOnAwaabsHazardImpl implements ICaseDuplicateChecker{
    private List<Case> duplicatesBasedOnTenancy;
    private List<Case> duplicatesBasedOnAddress;
    private List<Case> duplicatesBasedOnProperty; 

    public CaseDupeCheckBasedOnAwaabsHazardImpl(){
        this.duplicatesBasedOnTenancy = new List<Case>();
        this.duplicatesBasedOnAddress = new List<Case>();
        this.duplicatesBasedOnProperty = new List<Case>(); 
    }

    List<Case> caseRecords;
    Map<Id, List<Case>> duplicateCaseMapByCaseId{
        get{
            if(this.duplicateCaseMapByCaseId == null){
                this.duplicateCaseMapByCaseId = new Map<Id, List<Case>>();
                if(caseRecords != null){
                    for(Case caseRec : this.caseRecords){
                        this.duplicateCaseMapByCaseId.put(caseRec.Id, new List<Case>());
                    }
                }
            }
            return this.duplicateCaseMapByCaseId;
        }
        set;
    }

    public Map<Id, List<Case>> getDuplicate(List<Case> caseRecords, Id recordTypeId, String caseType) {
        this.caseRecords = caseRecords;
        if(this.caseRecords != null && !this.caseRecords.isEmpty()){
            for(Case caseRec : this.caseRecords){
                Boolean isAwaabsHazardReportedForCommunalLocation = new CaseService(caseRec).isAwaabsHazardReportedForCommunalRepair();
                if(isAwaabsHazardReportedForCommunalLocation == true){
                    if(!String.isBlank(caseRec.Property__c)){
                        this.duplicatesBasedOnProperty.add(caseRec);
                    } else{
                        this.duplicatesBasedOnAddress.add(caseRec);
                    }
                } else if(isAwaabsHazardReportedForCommunalLocation == false){
                    this.duplicatesBasedOnTenancy.add(caseRec);
                }
            }
        }

        if(!this.duplicatesBasedOnProperty.isEmpty()){
            this.duplicateCaseMapByCaseId.putAll(
                new CaseDupeCheckBasedOnProprtyImpl().getDuplicate(duplicatesBasedOnProperty, recordTypeId, caseType)
            );
        }
        if(!this.duplicatesBasedOnTenancy.isEmpty()){
            this.duplicateCaseMapByCaseId.putAll(
                new CaseDupeCheckBasedOnTenancyImpl().getDuplicate(duplicatesBasedOnTenancy, recordTypeId, caseType)
            );
        }
        if(!this.duplicatesBasedOnAddress.isEmpty()){
            this.duplicateCaseMapByCaseId.putAll(
                new HazardService(duplicatesBasedOnAddress).getDuplicatesBasedOnCaseAddress()
            );
        }

        return this.duplicateCaseMapByCaseId; 
    }
}
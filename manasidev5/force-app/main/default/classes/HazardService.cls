public inherited sharing class HazardService {
    private List<Case> caseRecs;
    
    public HazardService(List<Case> caseRecs) {
        this.caseRecs = caseRecs == null ? new List<Case>() : caseRecs;
    }

    private Map<Id, List<Case>> duplicateCasesByCaseIdMap;
    private List<Hazard__c> sourceHazardList;
    private Set<Id> duplicateHazardIds;
    private Map<Id, List<Hazard__c>> duplicateHazardsByCaseIdMap{
        get{
            if(this.duplicateHazardsByCaseIdMap == null){
                this.sourceHazardList = new List<Hazard__c>();
                this.duplicateCasesByCaseIdMap = new Map<Id, List<Case>>();
                this.duplicateHazardsByCaseIdMap = new Map<Id, List<Hazard__c>>();
                this.duplicateHazardIds = new Set<Id>();
                
                if(this.caseRecs != null && !this.caseRecs.isEmpty()){
                    for(Case caseRec : this.caseRecs){
                        this.sourceHazardList.add(buildHazardAddressFromParentCase(caseRec));
                        this.duplicateCasesByCaseIdMap.put(caseRec.Id, new List<Case>());
                        this.duplicateHazardsByCaseIdMap.put(caseRec.Id, new List<Hazard__c>());
                    }
                }

                Integer i = 0;
                for(List<Sobject> matchingHazardRecords : new FindDuplicateSObjectService().findDuplicates(this.sourceHazardList)){
                    List<Hazard__c> hazardRecList = new List<Hazard__c>();
                    if(!matchingHazardRecords.isEmpty()){
                        for(SObject obj : matchingHazardRecords){
                            hazardRecList.add((Hazard__c)obj);
                            this.duplicateHazardIds.add((Id)obj.get('Id'));
                        }
                        this.duplicateHazardsByCaseIdMap.put(this.caseRecs[i].Id, hazardRecList);
                    }
                    i++;
                }
            }
            return this.duplicateHazardsByCaseIdMap;
        }
        set;
    }
    
    private Map<Id, Hazard__c> duplicateHazardRecs{
        get{
            if(this.duplicateHazardRecs == null){
                this.duplicateHazardRecs = new Map<Id, Hazard__c>(); 
                if(!this.duplicateHazardIds.isEmpty()){
                    this.duplicateHazardRecs = new Map<Id, Hazard__c>([SELECT Id, Case__c,  Case__r.Id, 
                                        CaseType__c, Case__r.ContactId, Case__r.Property__c, Case__r.CaseNumber, 
                                        Case__r.CaseNumberUrl__c, Case__r.CaseType__c, Case__r.Status, 
                                        Case__r.OriginalReceivedDateTime__c, Case__r.OwnerId
                                    FROM Hazard__c 
                                    WHERE Case__r.IsClosed = false AND Id IN: this.duplicateHazardIds WITH SYSTEM_MODE]
                    );
                }
            }
            return this.duplicateHazardRecs;
        }
        set;
    }

    public Map<Id, List<Case>> getDuplicatesBasedOnCaseAddress(){
        for(Id caseId : this.duplicateHazardsByCaseIdMap.keySet()){
            List<Case> caseRecs = new List<Case>();
            for(Hazard__c hazRec : this.duplicateHazardsByCaseIdMap.get(caseId)){
                if(this.duplicateHazardRecs.get(hazRec.Id).Case__c != caseId && duplicateHazardRecs.containsKey(hazRec.Id)){
                    caseRecs.add(this.duplicateHazardRecs.get(hazRec.Id).Case__r);
                }
            }
            this.duplicateCasesByCaseIdMap.put(caseId, caseRecs);
        }

        return this.duplicateCasesByCaseIdMap;
    }

    private Hazard__c buildHazardAddressFromParentCase(Case caseRec) {
        Hazard__c hazRec = new Hazard__c();
        hazRec.CaseType__c = caseRec.CaseType__c;
        hazRec.Case__c = caseRec.Id;
        hazRec.AddressStreet__c = caseRec.Address__Street__s;
        hazRec.AddressCity__c = caseRec.Address__City__s;
        hazRec.AddressPostalCode__c = caseRec.Address__PostalCode__s?.deleteWhitespace().toUpperCase();
        return hazRec;
    }
}
public with sharing class AwaabsHazardToFieldSetMappingService {
    private static Map<String, AwaabsHazardToFieldSetMapping__mdt> awaabsHazardFSMappingByHazardSubType{
        get{
            if(awaabsHazardFSMappingByHazardSubType == null){
                awaabsHazardFSMappingByHazardSubType = new Map<String, AwaabsHazardToFieldSetMapping__mdt>();
                for(AwaabsHazardToFieldSetMapping__mdt mdRec : [SELECT Id, HazardType__c, HazardSubType__c,
                            IsActive__c, VersionName__c, FieldSetApiName__c, Description__c, EffectiveFrom__c
                        FROM AwaabsHazardToFieldSetMapping__mdt
                        WHERE IsActive__c = TRUE]){
                    if(awaabsHazardFSMappingByHazardSubType.containsKey(mdRec.HazardSubType__c)){
                        throw new AwaabsHazardToFieldSetMappingServiceException('Multiple active Field Set mappings found for Hazard Sub Type: '+
                                    mdRec.HazardSubType__c);
                    } else{
                        awaabsHazardFSMappingByHazardSubType.put(mdRec.HazardSubType__c, mdRec);
                    }
                }
            }
            return awaabsHazardFSMappingByHazardSubType;
        }
        private set;
    }

    private String hazardSubType;

    public AwaabsHazardToFieldSetMappingService(String hazardSubType){
        this.hazardSubType = hazardSubType;
    }

    public String getFieldSetApiName(){
        return awaabsHazardFSMappingByHazardSubType?.get(this.hazardSubType)?.FieldSetApiName__c;
    }

    public String getVersionName(){
        return awaabsHazardFSMappingByHazardSubType?.get(this.hazardSubType)?.VersionName__c;
    }

    public class AwaabsHazardToFieldSetMappingServiceException extends Exception{}
}
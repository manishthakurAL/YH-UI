public with sharing class RelationToCaseAwaabsImpl implements IRelationToCase {
    public String getRelation(Case caseRecord){
        Boolean hazardLocationIsCommunalRepair = new CaseService(caseRecord).isAwaabsHazardReportedForCommunalRepair();
        String relationToCase;
        if( hazardLocationIsCommunalRepair == true){
            relationToCase = CaseDecorator.CASE_REPORTER_REPORTING_AWAABS_ON_PROPERTY;
        }else if(hazardLocationIsCommunalRepair == false){
            relationToCase = CaseDecorator.CASE_TENANT;
        }
        return relationToCase;
    }
}
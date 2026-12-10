public without sharing class GetCaseMilestonesInvocable {

    public class Request {
        @InvocableVariable(label='Case Id' required=true)
        public Id caseId;
    }

    public class CaseMilestoneInfoResult{
        @AuraEnabled @InvocableVariable(label='Case Milestones')
        public List<CaseMilestoneInfoWrapper> caseMilestones;
    }

    @InvocableMethod(label='Get Case Milestones' description='Returns all milestones for the supplied Case')
    public static List<CaseMilestoneInfoResult> getCaseMilestones(List<Request> requests) {
        Set<Id> caseIds = new Set<Id>();

        for (Request req : requests) {
            if (req.caseId != null) {
                caseIds.add(req.caseId);
            }
        }

        List<CaseMilestoneInfoResult> caseMilestonesList = new List<CaseMilestoneInfoResult>();
        Map<Id, List<CaseMilestoneInfoWrapper>> milestoneByCaseId = new Map<Id, List<CaseMilestoneInfoWrapper>>();

        for (CaseMilestone milestone : [SELECT Id, CaseId, CompletionDate, MilestoneType.Name
                                        FROM CaseMilestone
                                        WHERE CaseId IN :caseIds]) {
            CaseMilestoneInfoWrapper mRec = new CaseMilestoneInfoWrapper(
                                                milestone.Id,
                                                milestone.MilestoneType.Name,
                                                milestone.CompletionDate
                                            );
            if (!milestoneByCaseId.containsKey(milestone.CaseId)) {
                milestoneByCaseId.put(milestone.CaseId, new List<CaseMilestoneInfoWrapper>());
            }
            milestoneByCaseId.get(milestone.CaseId).add(mRec);
        }

        for(Request req : requests){
            CaseMilestoneInfoResult res = new CaseMilestoneInfoResult();
            if(milestoneByCaseId.containsKey(req.caseId)){
                res.caseMilestones = milestoneByCaseId.get(req.caseId);
            }else{
                res.caseMilestones = new List<CaseMilestoneInfoWrapper>();
            }
            caseMilestonesList.add(res);
        }

        return caseMilestonesList;
    }
}
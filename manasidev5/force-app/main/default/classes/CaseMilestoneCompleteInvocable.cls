public without sharing class CaseMilestoneCompleteInvocable {
    @InvocableMethod(label='Case Milestone Complete' description='Case Milestone Complete based on Case Id')
    public static void execute(List<Id> caseIds){
        if(!caseIds.isEmpty()){
            System.enqueueJob(new CaseMilestoneCompleteService.CaseMilestoneCompleteQueueable(caseIds));
        }
    }
}
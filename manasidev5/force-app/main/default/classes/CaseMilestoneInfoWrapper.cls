public with sharing class CaseMilestoneInfoWrapper {
    
    @AuraEnabled @InvocableVariable(label='Case Milestone Id')
    public Id caseMilestoneId;

    @AuraEnabled @InvocableVariable(label='Milestone Type Name')
    public String milestoneTypeName;

    @AuraEnabled @InvocableVariable(label='Completion Date')
    public Datetime completionDate;

    @AuraEnabled @InvocableVariable(label='Is Completed')
    public Boolean isCompleted;

    public CaseMilestoneInfoWrapper(Id caseMilestoneId, String milestoneTypeName, Datetime completionDate) {
        this.caseMilestoneId = caseMilestoneId;
        this.milestoneTypeName = milestoneTypeName;
        this.completionDate = completionDate;
        this.isCompleted = completionDate != null;
    }
}
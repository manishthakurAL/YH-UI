public with sharing class CaseMilestoneValidatorService {

    private List<Case> newCases;

    public CaseMilestoneValidatorService(List<Case> newCases){
        this.newCases = newCases;
    }

    public void validate(){
        List<ICaseMilestoneValidator> validators = new List<ICaseMilestoneValidator>{
                                        new CaseMilestoneValidatorGenericImpl(this.newCases)
                                    };
        for(ICaseMilestoneValidator validator : validators){
            validator.validateMilestones();
        }
    }
}
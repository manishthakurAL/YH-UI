@isTest
private class TA_Case_BU_MilestoneValidatorTest {    

    private static List<Case> cachedCaseList;
    private static List<Case> caseList{
        get{
            if(cachedCaseList == null){
                cachedCaseList = UthCase.getAll();
                cachedCaseList[0].Status = CaseDecorator.STATUS_STAGE_CLOSED;
                cachedCaseList[1].Status = CaseDecorator.CASE_STATUS_AWAAB_ACTION;
                cachedCaseList[2].Status = CaseDecorator.STATUS_STAGE_CLOSED;
                cachedCaseList[3].Status = CaseDecorator.STATUS_STAGE_CLOSED;
            }
            return cachedCaseList;
        }
    }

    @testSetup
    static void setupTestData() {

        TriggerBase.bypass('Account');
        TriggerBase.bypass('Contact');

        Account account = UthAccount.build();
        insert account;

        Contact contact = UthContact.build(account.Id);
        insert contact;

        TriggerBase.clearBypass('Account');
        TriggerBase.clearBypass('Contact');

        TriggerBase.bypass('Case');
        List<Case> caseList = new List<Case>();
        caseList.add(UthCase.buildAwaabsLawHazardCase(contact.Id, CaseDecorator.PRIORITY_SIGNIFICANT, null));
        caseList.add(UthCase.buildAwaabsLawHazardCase(contact.Id, CaseDecorator.PRIORITY_SIGNIFICANT, null));
        caseList.add(UthCase.buildAwaabsLawHazardCase(contact.Id, CaseDecorator.PRIORITY_SIGNIFICANT, null));
        caseList.add(UthCase.buildAwaabsLawHazardCase(contact.Id, CaseDecorator.PRIORITY_SIGNIFICANT, null));
        insert caseList;
        TriggerBase.clearBypass('Case');
    }

    @isTest
    static void testMilestoneInvestigateAndIdentify(){

        if(caseList != null){            
            cachedCaseList[2].InvestigationMilestoneBreachReason__c = CaseDecorator.CASE_MILESTONE_BREACH_CUSTOMER_AVAILABILITY;
        }

        List<CaseMilestone> milestonesViolated = new List<CaseMilestone>();
        milestonesViolated.add(UthCaseMilestone.build(CaseMilestoneDecorator.CASE_MILESTONE_INVESTIGATE_AND_IDENTIFY, true));

        CaseMilestoneValidatorGenericImpl validator = new CaseMilestoneValidatorGenericImpl(caseList);
        validator.caseMilestonesByCaseId = new Map<Id, List<CaseMilestone>>{caseList[0].Id => milestonesViolated, caseList[1].Id => milestonesViolated, caseList[2].Id => milestonesViolated, caseList[3].Id => null};

        Test.startTest();
        validator.validateMilestones();
        Test.stopTest();        

        for(Case caseRecord : caseList){
            if(caseRecord.Id == caseList[0].Id){
                System.assert(caseRecord.hasErrors(), 'Expected validation errors to be added to the Case');

                Set<String> actualMessages = new Set<String>();
                for(Database.Error err : caseRecord.getErrors()){
                    actualMessages.add(err.getMessage());
                }
                
                System.assert(actualMessages.contains(
                    'Investigate and Identify Milestone is violated : The InvestigationMilestoneBreachReason__c field is required to move stage to Closed'
                ));
            } else {
                System.assert(!caseRecord.hasErrors(), 'Expected no validation errors to be added to the Case');
            }
        }
    }

    @isTest
    static void testMilestoneCustomerReport(){

        if(caseList != null){            
            cachedCaseList[2].CustomerReportMilestoneBreachReason__c = CaseDecorator.CASE_MILESTONE_BREACH_CUSTOMER_AVAILABILITY;
        }

        List<CaseMilestone> milestonesViolated = new List<CaseMilestone>();
        milestonesViolated.add(UthCaseMilestone.build(CaseMilestoneDecorator.CASE_MILESTONE_CUSTOMER_REPORT, true));

        CaseMilestoneValidatorGenericImpl validator = new CaseMilestoneValidatorGenericImpl(caseList);
        validator.caseMilestonesByCaseId = new Map<Id, List<CaseMilestone>>{caseList[0].Id => milestonesViolated, caseList[1].Id => milestonesViolated, caseList[2].Id => milestonesViolated, caseList[3].Id => null};

        Test.startTest();
        validator.validateMilestones();
        Test.stopTest();        

        for(Case caseRecord : caseList){
            if(caseRecord.Id == caseList[0].Id){
                System.assert(caseRecord.hasErrors(), 'Expected validation errors to be added to the Case');

                Set<String> actualMessages = new Set<String>();
                for(Database.Error err : caseRecord.getErrors()){
                    actualMessages.add(err.getMessage());
                }
                
                System.assert(actualMessages.contains(
                    'Produce the Customer Report Milestone is violated : The CustomerReportMilestoneBreachReason__c field is required to move stage to Closed'
                ));
            } else {
                System.assert(!caseRecord.hasErrors(), 'Expected no validation errors to be added to the Case');
            }
        }
    }

    @isTest
    static void testMilestoneBeginFurtherWorks(){

        if(caseList != null){            
            cachedCaseList[2].BeginFurtherWorksMilestoneBreach__c = CaseDecorator.CASE_MILESTONE_BREACH_CUSTOMER_AVAILABILITY;
        }

        List<CaseMilestone> milestonesViolated = new List<CaseMilestone>();
        milestonesViolated.add(UthCaseMilestone.build(CaseMilestoneDecorator.CASE_MILESTONE_BEGIN_FURTHER_WORKS, true));

        CaseMilestoneValidatorGenericImpl validator = new CaseMilestoneValidatorGenericImpl(caseList);
        validator.caseMilestonesByCaseId = new Map<Id, List<CaseMilestone>>{caseList[0].Id => milestonesViolated, caseList[1].Id => milestonesViolated, caseList[2].Id => milestonesViolated, caseList[3].Id => null};

        Test.startTest();
        validator.validateMilestones();
        Test.stopTest();        

        for(Case caseRecord : caseList){
            if(caseRecord.Id == caseList[0].Id){
                System.assert(caseRecord.hasErrors(), 'Expected validation errors to be added to the Case');

                Set<String> actualMessages = new Set<String>();
                for(Database.Error err : caseRecord.getErrors()){
                    actualMessages.add(err.getMessage());
                }
                
                System.assert(actualMessages.contains(
                    'Begin or Take Steps to Begin Further Works Milestone is violated : The BeginFurtherWorksMilestoneBreach__c field is required to move stage to Closed'
                ));
            } else {
                System.assert(!caseRecord.hasErrors(), 'Expected no validation errors to be added to the Case');
            }
        }
    }
    
    @isTest
    static void testMilestoneSafetyWorks(){

        if(caseList != null){            
            cachedCaseList[2].SafetyWorksMilestoneBreachReason__c = CaseDecorator.CASE_MILESTONE_BREACH_CUSTOMER_AVAILABILITY;
        }

        List<CaseMilestone> milestonesViolated = new List<CaseMilestone>();
        milestonesViolated.add(UthCaseMilestone.build(CaseMilestoneDecorator.CASE_MILESTONE_SAFETY_WORKS, true));

        CaseMilestoneValidatorGenericImpl validator = new CaseMilestoneValidatorGenericImpl(caseList);
        validator.caseMilestonesByCaseId = new Map<Id, List<CaseMilestone>>{caseList[0].Id => milestonesViolated, caseList[1].Id => milestonesViolated, caseList[2].Id => milestonesViolated, caseList[3].Id => null};

        Test.startTest();
        validator.validateMilestones();
        Test.stopTest();        

        for(Case caseRecord : caseList){
            if(caseRecord.Id == caseList[0].Id){
                System.assert(caseRecord.hasErrors(), 'Expected validation errors to be added to the Case');

                Set<String> actualMessages = new Set<String>();
                for(Database.Error err : caseRecord.getErrors()){
                    actualMessages.add(err.getMessage());
                }
                
                System.assert(actualMessages.contains(
                    'Safety Works to be carried out Milestone is violated : The SafetyWorksMilestoneBreachReason__c field is required to move stage to Closed'
                ));
            } else {
                System.assert(!caseRecord.hasErrors(), 'Expected no validation errors to be added to the Case');
            }
        }
    }
    
    @isTest
    static void testMilestoneStartFurtherWorks(){

        if(caseList != null){            
            cachedCaseList[2].FurtherWorksMilestoneBreachReason__c = CaseDecorator.CASE_MILESTONE_BREACH_CUSTOMER_AVAILABILITY;
        }

        List<CaseMilestone> milestonesViolated = new List<CaseMilestone>();
        milestonesViolated.add(UthCaseMilestone.build(CaseMilestoneDecorator.CASE_MILESTONE_START_FURTHER_WORKS, true));

        CaseMilestoneValidatorGenericImpl validator = new CaseMilestoneValidatorGenericImpl(caseList);
        validator.caseMilestonesByCaseId = new Map<Id, List<CaseMilestone>>{caseList[0].Id => milestonesViolated, caseList[1].Id => milestonesViolated, caseList[2].Id => milestonesViolated, caseList[3].Id => null};

        Test.startTest();
        validator.validateMilestones();
        Test.stopTest();        

        for(Case caseRecord : caseList){
            if(caseRecord.Id == caseList[0].Id){
                System.assert(caseRecord.hasErrors(), 'Expected validation errors to be added to the Case');

                Set<String> actualMessages = new Set<String>();
                for(Database.Error err : caseRecord.getErrors()){
                    actualMessages.add(err.getMessage());
                }
                
                System.assert(actualMessages.contains(
                    'Start Further Works Milestone is violated : The FurtherWorksMilestoneBreachReason__c field is required to move stage to Closed'
                ));
            } else {
                System.assert(!caseRecord.hasErrors(), 'Expected no validation errors to be added to the Case');
            }
        }
    }
    
    @isTest
    static void testMilestoneEmergencyInvestigation(){

        if(caseList != null){            
            cachedCaseList[2].InvestigationMilestoneBreachReason__c = CaseDecorator.CASE_MILESTONE_BREACH_CUSTOMER_AVAILABILITY;
        }

        List<CaseMilestone> milestonesViolated = new List<CaseMilestone>();
        milestonesViolated.add(UthCaseMilestone.build(CaseMilestoneDecorator.CASE_MILESTONE_EMERGENCY_INVESTIGATION, true));

        CaseMilestoneValidatorGenericImpl validator = new CaseMilestoneValidatorGenericImpl(caseList);
        validator.caseMilestonesByCaseId = new Map<Id, List<CaseMilestone>>{caseList[0].Id => milestonesViolated, caseList[1].Id => milestonesViolated, caseList[2].Id => milestonesViolated, caseList[3].Id => null};

        Test.startTest();
        validator.validateMilestones();
        Test.stopTest();        

        for(Case caseRecord : caseList){
            if(caseRecord.Id == caseList[0].Id){
                System.assert(caseRecord.hasErrors(), 'Expected validation errors to be added to the Case');

                Set<String> actualMessages = new Set<String>();
                for(Database.Error err : caseRecord.getErrors()){
                    actualMessages.add(err.getMessage());
                }
                
                System.assert(actualMessages.contains(
                    'Emergency Investigation to be carried out Milestone is violated : The InvestigationMilestoneBreachReason__c field is required to move stage to Closed'
                ));
            } else {
                System.assert(!caseRecord.hasErrors(), 'Expected no validation errors to be added to the Case');
            }
        }
    }
    
    @isTest
    static void testMilestoneEmergencyWork(){

        if(caseList != null){            
            cachedCaseList[2].ReasonforMilestoneBreach__c = CaseDecorator.CASE_MILESTONE_BREACH_CUSTOMER_AVAILABILITY;
        }

        List<CaseMilestone> milestonesViolated = new List<CaseMilestone>();
        milestonesViolated.add(UthCaseMilestone.build(CaseMilestoneDecorator.CASE_MILESTONE_EMERGENCY_WORK, true));

        CaseMilestoneValidatorGenericImpl validator = new CaseMilestoneValidatorGenericImpl(caseList);
        validator.caseMilestonesByCaseId = new Map<Id, List<CaseMilestone>>{caseList[0].Id => milestonesViolated, caseList[1].Id => milestonesViolated, caseList[2].Id => milestonesViolated, caseList[3].Id => null};

        Test.startTest();
        validator.validateMilestones();
        Test.stopTest();        

        for(Case caseRecord : caseList){
            if(caseRecord.Id == caseList[0].Id){
                System.assert(caseRecord.hasErrors(), 'Expected validation errors to be added to the Case');

                Set<String> actualMessages = new Set<String>();
                for(Database.Error err : caseRecord.getErrors()){
                    actualMessages.add(err.getMessage());
                }
                
                System.assert(actualMessages.contains(
                    'Emergency work to be carried out Milestone is violated : The ReasonforMilestoneBreach__c field is required to move stage to Closed'
                ));
            } else {
                System.assert(!caseRecord.hasErrors(), 'Expected no validation errors to be added to the Case');
            }
        }
    }

}
@isTest
private class TA_Case_BIU_BreachASBSetCategoryTest {

    @TestSetup
    static void makeData(){
        TriggerBase.bypass('Account');
        TriggerBase.bypass('Contact');
        TriggerBase.bypass('Case');

        MetadataTriggerHandler.bypass(TA_Case_BI_ValidateUserPermissions.class.getName()); 
        
        Account anAccount = UthAccount.build();
        insert anAccount;

        Contact aContact = UthContact.build(anAccount.Id);
        insert aContact; 

        YH_Property__c aProperty = UthProperty.buildPropertyWithDesignAssumptions('Leeds',
        PropertyDecorator.HOUSINGPURPOSE_GENERAL_NEEDS, 'E08000035', 
        PropertyDecorator.RENT_TYPE_SOCIAL_RENT,
        PropertyDecorator.PRODUCT_TYPE_LOW_COST_RENTAL);
        insert aProperty;

        YH_Tenancy__c atenancy = UthTenancy.build(aProperty.Id, true, TenancyDecorator.TENANCY_TYPE_SOLO);
        atenancy.StartDate__c = System.today()-10; 
        insert atenancy;

        Case aCase = UthCase.buildBreachAndASBCaseWithTenancyAndReporter(aContact.Id, atenancy.Id, aContact.Id);
        insert aCase;

        MetadataTriggerHandler.clearbypass(TA_Case_BI_ValidateUserPermissions.class.getName());
        TriggerBase.clearBypass('Account');
        TriggerBase.clearBypass('Contact');
        TriggerBase.clearBypass('Case');
    }

    @isTest
    static void caseCreationWithASBIssue() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())){
            MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            MetadataTriggerHandler.bypass(TA_Permissions_BU_CheckPermission.class.getName());
            Case aCase = UthCase.getAll()[0];
            aCase.Issue__c = CaseDecorator.CASE_ISSUE_TYPE_ARSON;
            update aCase;
            
            MetadataTriggerHandler.clearbypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            MetadataTriggerHandler.clearbypass(TA_Permissions_BU_CheckPermission.class.getName());   
        }
        Test.stopTest();

        Case updatedCase = UthCase.getAll()[0];
        Assert.areEqual(CaseDecorator.CASE_CATEGORY_ASB, updatedCase.Category__c, 'Category should be set to ASB');
    }

    @isTest
    static void caseCreationWithBreachIssue() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())){
            MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            MetadataTriggerHandler.bypass(TA_Permissions_BU_CheckPermission.class.getName());
            Case aCase = UthCase.getAll()[0];
            aCase.Issue__c = CaseDecorator.CASE_ISSUE_TYPE_NO_ACCESS;
            update aCase;

            MetadataTriggerHandler.clearbypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            MetadataTriggerHandler.clearbypass(TA_Permissions_BU_CheckPermission.class.getName());   
        }
        Test.stopTest();

        Case updatedCase = UthCase.getAll()[0];
        Assert.areEqual(CaseDecorator.CASE_CATEGORY_BREACH, updatedCase.Category__c, 'Category should be set to Breach');

    }

    @isTest
    static void caseCreationWithBreachAndASBIssue() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())){
            MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            MetadataTriggerHandler.bypass(TA_Permissions_BU_CheckPermission.class.getName());
            Case aCase = UthCase.getAll()[0];
            aCase.Issue__c = CaseDecorator.CASE_ISSUE_TYPE_NO_ACCESS + '; ' + CaseDecorator.CASE_ISSUE_TYPE_ARSON;
            update aCase;

            MetadataTriggerHandler.clearbypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            MetadataTriggerHandler.clearbypass(TA_Permissions_BU_CheckPermission.class.getName());   
        }
        Test.stopTest();

        Case updatedCase = UthCase.getAll()[0];
        Assert.areEqual(CaseDecorator.CASE_CATEGORY_BREACH_ASB, updatedCase.Category__c, 'Category should be set to Breach & ASB');

    }

    @isTest
    static void caseCreationWithNoIssue() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())){
            MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            MetadataTriggerHandler.bypass(TA_Permissions_BU_CheckPermission.class.getName());
            Case aCase = UthCase.getAll()[0];
            aCase.Issue__c = '';
            update aCase;

            MetadataTriggerHandler.clearbypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            MetadataTriggerHandler.clearbypass(TA_Permissions_BU_CheckPermission.class.getName());   
        }
        Test.stopTest();

        Case updatedCase = UthCase.getAll()[0];
        Assert.areEqual(null, updatedCase.Category__c, 'Category should be blank');


    }

    @isTest
    static void caseUpdateBreachAndASBCaseWithBreachIssueRemoved() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())){
            MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            MetadataTriggerHandler.bypass(TA_Permissions_BU_CheckPermission.class.getName());
            Case aCase = UthCase.getAll()[0];
            aCase.Issue__c = CaseDecorator.CASE_ISSUE_TYPE_NO_ACCESS + '; ' + CaseDecorator.CASE_ISSUE_TYPE_ARSON;
            update aCase;

            Case updatedCase = UthCase.getAll()[0];
            Assert.areEqual(CaseDecorator.CASE_CATEGORY_BREACH_ASB, updatedCase.Category__c, 'Initial Category should be set to Breach & ASB');

            updatedCase.Issue__c = CaseDecorator.CASE_ISSUE_TYPE_ARSON;
            update updatedCase;

            MetadataTriggerHandler.clearbypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            MetadataTriggerHandler.clearbypass(TA_Permissions_BU_CheckPermission.class.getName());   
        }
        Test.stopTest();

        Case finalCase = UthCase.getAll()[0];
        Assert.areEqual(CaseDecorator.CASE_CATEGORY_ASB, finalCase.Category__c, 'Final Category should be ASB');
    }

    @isTest
    static void caseUpdateBreachCaseWithASBIssueRemoved() {
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())){
            MetadataTriggerHandler.bypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            MetadataTriggerHandler.bypass(TA_Permissions_BU_CheckPermission.class.getName());
            Case aCase = UthCase.getAll()[0];
            aCase.Issue__c = CaseDecorator.CASE_ISSUE_TYPE_NO_ACCESS + '; ' + CaseDecorator.CASE_ISSUE_TYPE_ARSON;
            update aCase;

            Case updatedCase = UthCase.getAll()[0];
            Assert.areEqual(CaseDecorator.CASE_CATEGORY_BREACH_ASB, updatedCase.Category__c, 'Initial Category should be set to Breach & ASB');

            updatedCase.Issue__c = CaseDecorator.CASE_ISSUE_TYPE_NO_ACCESS;
            update updatedCase;

            MetadataTriggerHandler.clearbypass(TA_Case_BU_ValidateUserPermissions.class.getName());
            MetadataTriggerHandler.clearbypass(TA_Permissions_BU_CheckPermission.class.getName());   
        }
        Test.stopTest();

        Case finalCase = UthCase.getAll()[0];
        Assert.areEqual(CaseDecorator.CASE_CATEGORY_BREACH, finalCase.Category__c, 'Final Category should be Breach');

    }
}
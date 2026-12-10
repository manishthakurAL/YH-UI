@isTest
public with sharing class TenancyChangeServiceTest {
    @TestSetup
    static void makeData(){
        UthFeatureSwitches.enableCaseChangesRT();
        TriggerBase.bypass('Account');
        List<Account> accountList = new List<Account>();
        accountList.add(UthAccount.buildPersonAccount('accFN1', 'accLN1'));
        accountList.add(UthAccount.buildPersonAccount('accFN2', 'accLN2'));
        accountList.add(UthAccount.buildPersonAccount('accFN3', 'accLN3'));
        insert accountList;

        Contact contact1;
        Contact contact2;
        Contact contact3;

        for(Contact contact : UthContact.getAll()){
            if(contact.LastName == 'accLN1') {
                contact1 = contact;
            } else if(contact.LastName == 'accLN2'){
                contact2 = contact;
            } else if(contact.LastName == 'accLN3'){
                contact3 = contact;
            }
        }

        YH_Property__c aproperty = uthProperty.buildPropertyWithDesignAssumptions(
            PropertyDecorator.AUTHORITY_BARNSLEY,
            PropertyDecorator.HOUSINGPURPOSE_HOUSING_FOR_OLD_PEOPLE,
            PropertyDecorator.AUTHCODE_E08000038,
            PropertyDecorator.RENT_TYPE_INTERMEDIATE_RENT,
            PropertyDecorator.PRODUCT_TYPE_EXTRA_CARE
            );
        insert aproperty;
    
        List<YH_Tenancy__c> tenancyList = new List<YH_Tenancy__c>();
        tenancyList.add(UthTenancy.build(aproperty.Id, true, TenancyDecorator.TENANCY_TYPE_SOLO,
                        System.today() + 30,  TenancyDecorator.TENANCY_AGREEMENT_TYPE_STARTER));
        tenancyList.add(UthTenancy.build(aproperty.Id, true, TenancyDecorator.TENANCY_TYPE_JOINT));
        insert tenancyList;

        YH_Tenancy__c tenancySolo;
        YH_Tenancy__c tenancyJoint;

        for(YH_Tenancy__c tenancy : UthTenancy.getAll()){
            if(tenancy.YH_TenancyType__c == TenancyDecorator.TENANCY_TYPE_SOLO){
                tenancySolo = tenancy;
            } else if(tenancy.YH_TenancyType__c == TenancyDecorator.TENANCY_TYPE_JOINT){
                tenancyJoint = tenancy;
            }
        }

        List<Member__c> memberList = new List<Member__c>();
            memberList.add(UthMember.build(contact1.Id, tenancySolo.Id, MemberDecorator.TYPE_SOLO));
            memberList.add(UthMember.build(contact2.Id, tenancyJoint.Id, MemberDecorator.TYPE_JOINT));
            memberList.add(UthMember.build(contact3.Id, tenancyJoint.Id, MemberDecorator.TYPE_JOINT));
            insert memberList;

        TriggerBase.clearBypass('Account'); 
    }
    

    @isTest
    static void testTenancyChangeProcess12MonthReview(){
        String actualErrorMsg = '';
        YH_Tenancy__c soloTenancy;
        for(YH_Tenancy__c tenancy : UthTenancy.getAll()){
            if(tenancy.YH_TenancyType__c == TenancyDecorator.TENANCY_TYPE_SOLO){
                soloTenancy = tenancy;
            }
        }
        Contact soloContact;
        for (Contact contact : UthContact.getAll()) {
            if (contact.LastName == 'accLN1') {
                soloContact = contact;
            }
        }

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())){
            Id currentUserId = UthUser.createNonAdminUser(UserDecorator.ROLE_CUSTOMER_EXPERIENCE_MANAGER, UserDecorator.PROFILE_CUSTOMER_SUCCESS);
            Id permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_CHANGES_CASE_CREATE_AT_NEW).Id;
            PermissionSetAssignment permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(currentUserId, permissionSetId);
            
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(currentUserId, permissionSetId);
            }
            permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_CHANGES_CASE_UPDATE).Id;
            permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(currentUserId, permissionSetId);
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(currentUserId, permissionSetId);
            }
            System.runAs(new User(Id = currentUserId)) {
                try {
                    Case caseRec = UthCase.buildChangesCase(soloContact.Id, CaseDecorator.CASETYPE_STARTERTENANCY12MONTHREVIEW, soloTenancy.Id);
                    insert caseRec;
                    caseRec.Status = CaseDecorator.STATUS_STAGE_CLOSED;
                    TenancyChange__c tenchange = UthTenancyChange.getAll()[0];
                    tenchange.DeferReviewDate__c = System.today() + 1;
                    tenchange.DeferReason__c = 'Test';
                    update tenchange;
                    caseRec.CaseOutCome__c = CaseDecorator.CASE_OUTCOME_DEFER;
                    caseRec.ClosureReason__c = 'Test';
                    update caseRec;
                }catch (Exception exp){
                    actualErrorMsg = exp.getMessage();
                    if(!actualErrorMsg.contains('Change')){
                        throw new StringException(exp.getMessage());
                    }
                }    
            }
            Test.stopTest();
        }
        Assert.areEqual( System.today() + 1, UthTenancy.getTenancyById(soloTenancy.Id).DeferReviewDate9month__c ,'Date should match');
    }
    
    @isTest
    static void testTenancyChangeProcess12MonthExtend(){
        String actualErrorMsg = '';
        Date currentConversionDate;
        YH_Tenancy__c soloTenancy;
        for(YH_Tenancy__c tenancy : UthTenancy.getAll()){
            if(tenancy.YH_TenancyType__c == TenancyDecorator.TENANCY_TYPE_SOLO){
                soloTenancy = tenancy;
            }
        }
        Contact soloContact;
        for (Contact contact : UthContact.getAll()) {
            if (contact.LastName == 'accLN1') {
                soloContact = contact;
            }
        }

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())){
            Id currentUserId = UthUser.createNonAdminUser(UserDecorator.ROLE_CUSTOMER_EXPERIENCE_MANAGER, UserDecorator.PROFILE_CUSTOMER_SUCCESS);
            Id permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_CHANGES_CASE_CREATE_AT_NEW).Id;
            PermissionSetAssignment permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(currentUserId, permissionSetId);
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(currentUserId, permissionSetId);
            }
            permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_CHANGES_CASE_UPDATE).Id;
            permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(currentUserId, permissionSetId);
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(currentUserId, permissionSetId);
            }
            System.runAs(new User(Id = currentUserId)) {
                try {
                    currentConversionDate = UthTenancy.getTenancyById(soloTenancy.Id).ConversionDate__c;
                    Case caseRec = UthCase.buildChangesCase(soloContact.Id, CaseDecorator.CASETYPE_STARTERTENANCY12MONTHREVIEW, UthTenancy.getTenancyById(soloTenancy.Id).Id);
                    insert caseRec;
                    caseRec.Status = CaseDecorator.STATUS_STAGE_CLOSED;
                    TenancyChange__c tenchange = UthTenancyChange.getAll()[0];
                    tenchange.ExtensionReasonDetail__c = 'test';
                    tenchange.ExtensionReason__c = 'ASB';
                    update tenchange;
                    caseRec.CaseOutCome__c = CaseDecorator.CASE_OUTCOME_EXTEND;
                    caseRec.ClosureReason__c = 'Test';
                    update caseRec;
                }catch (Exception exp){
                    actualErrorMsg = exp.getMessage();
                    if(!actualErrorMsg.contains('Change')){
                        throw new StringException(exp.getMessage());
                    }
                }    
            }
            Test.stopTest();
        }
        Assert.areEqual(  currentConversionDate.addmonths(6), UthTenancy.getTenancyById(soloTenancy.Id).ConversionDate__c ,'Date should match');
        Assert.areEqual(  true, UthTenancy.getTenancyById(soloTenancy.Id).IsStarterTenancyExtended__c ,'Tenancy extended');

    }


    
    @isTest
    static void testTenancyChangeProcess18MonthReview(){
        String actualErrorMsg = '';
        YH_Tenancy__c soloTenancy;
        for(YH_Tenancy__c tenancy : UthTenancy.getAll()){
            if(tenancy.YH_TenancyType__c == TenancyDecorator.TENANCY_TYPE_SOLO){
                soloTenancy = tenancy;
            }
        }
        Contact soloContact;
        for (Contact contact : UthContact.getAll()) {
            if (contact.LastName == 'accLN1') {
                soloContact = contact;
            }
        }

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())){
            Id currentUserId = UthUser.createNonAdminUser(UserDecorator.ROLE_CUSTOMER_EXPERIENCE_MANAGER, UserDecorator.PROFILE_CUSTOMER_SUCCESS);
            Id permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_CHANGES_CASE_CREATE_AT_NEW).Id;
            PermissionSetAssignment permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(currentUserId, permissionSetId);
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(currentUserId, permissionSetId);
            }
            permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_CHANGES_CASE_UPDATE).Id;
            permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(currentUserId, permissionSetId);
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(currentUserId, permissionSetId);
            }
            System.runAs(new User(Id = currentUserId)) {
                try {
                    Case caseRec = UthCase.buildChangesCase(soloContact.Id, CaseDecorator.CASETYPE_STARTERTENANCY18MONTHREVIEW, UthTenancy.getTenancyById(soloTenancy.Id).Id);
                    insert caseRec;
                    caseRec.Status = CaseDecorator.STATUS_STAGE_CLOSED;
                    TenancyChange__c tenchange = UthTenancyChange.getAll()[0];
                    tenchange.DeferReviewDate__c = System.today() + 1;
                    tenchange.DeferReason__c = 'Test';
                    update tenchange;
                    caseRec.CaseOutCome__c = CaseDecorator.CASE_OUTCOME_DEFER;
                    caseRec.ClosureReason__c = 'Test';
                    update caseRec;
                }catch (Exception exp){
                    actualErrorMsg = exp.getMessage();
                    if(!actualErrorMsg.contains('Change')){
                        throw new StringException(exp.getMessage());
                    }
                }    
            }
            Test.stopTest();
        }
        Assert.areEqual( System.today() + 1, UthTenancy.getTenancyById(soloTenancy.Id).DeferReviewDate15month__c ,'Date should match');
    }

    @isTest
    static void testTenancyChangeProcessConvert(){
        String actualErrorMsg = '';
        YH_Tenancy__c soloTenancy;
        for(YH_Tenancy__c tenancy : UthTenancy.getAll()){
            if(tenancy.YH_TenancyType__c == TenancyDecorator.TENANCY_TYPE_SOLO){
                soloTenancy = tenancy;
            }
        }
        Contact soloContact;
        for (Contact contact : UthContact.getAll()) {
            if (contact.LastName == 'accLN1') {
                soloContact = contact;
            }
        }

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())){
            Id currentUserId = UthUser.createNonAdminUser(UserDecorator.ROLE_CUSTOMER_EXPERIENCE_MANAGER, UserDecorator.PROFILE_CUSTOMER_SUCCESS);
            Id permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_CHANGES_CASE_CREATE_AT_NEW).Id;
            PermissionSetAssignment permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(currentUserId, permissionSetId);
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(currentUserId, permissionSetId);
            }
            permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_CHANGES_CASE_UPDATE).Id;
            permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(currentUserId, permissionSetId);
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(currentUserId, permissionSetId);
            }
            System.runAs(new User(Id = currentUserId)) {
                try {
                    Case caseRec = UthCase.buildChangesCase(soloContact.Id, CaseDecorator.CASETYPE_STARTERTENANCY18MONTHREVIEW, UthTenancy.getTenancyById(soloTenancy.Id).Id);
                    insert caseRec;
                    caseRec.Status = CaseDecorator.STATUS_STAGE_CLOSED;
                    caseRec.CaseOutCome__c = CaseDecorator.CASE_OUTCOME_CONVERT;
                    caseRec.ClosureReason__c = 'Test';
                    update caseRec;
                }catch (Exception exp){
                    actualErrorMsg = exp.getMessage();
                    if(!actualErrorMsg.contains('Change')){
                        throw new StringException(exp.getMessage());
                    }
                }    
            }
            Test.stopTest();
        }
        Assert.areEqual(true, UthTenancy.getTenancyById(soloTenancy.Id).StarterTenancyMarkedForConversion__c ,'Is starter tenancy converted should be set to true');
    }

    @isTest
    static void testDOATSuccessorTenancyUpdate() {
        YH_Tenancy__c jointTenancy;
        for(YH_Tenancy__c tenancy : UthTenancy.getAll()){
            if(tenancy.YH_TenancyType__c == TenancyDecorator.TENANCY_TYPE_SOLO){
                jointTenancy = tenancy;
            }
        }
        Contact jointContact1;
        Contact jointContact2;
        for (Contact contact : UthContact.getAll()) {
            if (contact.LastName == 'accLN2') {
                jointContact1 = contact;
            } else if (contact.LastName == 'accLN3') {
                jointContact2 = contact;
            }
        }
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())){
            Id currentUserId = UthUser.createNonAdminUser(UserDecorator.ROLE_CUSTOMER_EXPERIENCE_MANAGER, UserDecorator.PROFILE_CUSTOMER_SUCCESS);
            Id permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_CHANGES_CASE_CREATE_AT_NEW).Id;
            PermissionSetAssignment permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(currentUserId, permissionSetId);
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(currentUserId, permissionSetId);
            }
            permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_CHANGES_CASE_UPDATE).Id;
            permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(currentUserId, permissionSetId);
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(currentUserId, permissionSetId);
            }
            System.runAs(new User(Id = currentUserId)) {

                Case testCase = UthCase.buildDeathOfTenantSuccessor(jointContact1.Id);
                testCase.Tenancy__c = jointTenancy.Id;
                insert testCase;
                CaseRole__c applicant = UthCaseRole.build(testCase.Id, jointContact2.Id, CaseRoleDecorator.APPLICANT_ROLE);
                insert applicant;
                TenancyChange__c testChange = UthTenancyChange.getAll()[0];
                testChange.SuccessionDate__c = System.today() + 2;
                update testChange;
                testCase.Status = CaseDecorator.STATUS_STAGE_CLOSED;
                testCase.ClosureReason__c = 'Test';
                testCase.CaseOutcome__c = CaseDecorator.CASE_OUTCOME_COMPLETED;
                testCase.DateOfDeath__c = System.today();
                update testCase;
                  
            }
            Test.stopTest();
        }
        
            YH_Tenancy__c testTenancy = UthTenancy.getTenancyById(jointTenancy.Id);

            Assert.areEqual(true, testTenancy.SuccessionGranted__c, 'Succession Granted should be true for Death of a tenant (successor) case type with completed outcome');
    }

        @isTest
    static void testDOATSuccessorTenancyUpdateOutcomeNotCompleted() {
        YH_Tenancy__c jointTenancy;
        for(YH_Tenancy__c tenancy : UthTenancy.getAll()){
            if(tenancy.YH_TenancyType__c == TenancyDecorator.TENANCY_TYPE_SOLO){
                jointTenancy = tenancy;
            }
        }
        Contact jointContact1;
        Contact jointContact2;
        for (Contact contact : UthContact.getAll()) {
            if (contact.LastName == 'accLN2') {
                jointContact1 = contact;
            } else if (contact.LastName == 'accLN3') {
                jointContact2 = contact;
            }
        }
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())){
            Id currentUserId = UthUser.createNonAdminUser(UserDecorator.ROLE_CUSTOMER_EXPERIENCE_MANAGER, UserDecorator.PROFILE_CUSTOMER_SUCCESS);
            Id permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_CHANGES_CASE_CREATE_AT_NEW).Id;
            PermissionSetAssignment permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(currentUserId, permissionSetId);
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(currentUserId, permissionSetId);
            }
            permissionSetId = UthPermissionSet.getByName(UthPermissionSet.PROFILE_NAME_CHANGES_CASE_UPDATE).Id;
            permissionSetAssignment = UthPermissionSet.getPermissionSetAssignment(currentUserId, permissionSetId);
            if (permissionSetAssignment == null) {
                UthPermissionSet.setPermissionSet(currentUserId, permissionSetId);
            }
            System.runAs(new User(Id = currentUserId)) {

                Case testCase = UthCase.buildDeathOfTenantSuccessor(jointContact1.Id);
                testCase.Tenancy__c = jointTenancy.Id;
                insert testCase;
                CaseRole__c applicant = UthCaseRole.build(testCase.Id, jointContact2.Id, CaseRoleDecorator.APPLICANT_ROLE);
                insert applicant;
                TenancyChange__c testChange = UthTenancyChange.getAll()[0];
                testChange.SuccessionDate__c = System.today() + 2;
                update testChange;
                testCase.Status = CaseDecorator.STATUS_STAGE_CLOSED;
                testCase.ClosureReason__c = 'Test';
                testCase.CaseOutcome__c = CaseDecorator.CASE_OUTCOME_REFUSED;
                testCase.DateOfDeath__c = System.today();
                update testCase;
                  
            }
            Test.stopTest();
        }
        
            YH_Tenancy__c testTenancy = UthTenancy.getTenancyById(jointTenancy.Id);

            Assert.areEqual(false, testTenancy.SuccessionGranted__c, 'Succession Granted should be true for Death of a tenant (successor) case type with completed outcome');
    }
}
@isTest(seeAllData=false)
public with sharing class CaseDupeCheckerOnOpenAndClosedImplTest {
    @testSetup
        static void setUpTestData(){
            UthFeatureSwitches.enableAllRT();

        	TriggerBase.bypass('Account');
            TriggerBase.bypass('Case');
        	List<Account> accountList = new List<Account>();
            accountList.add(UthAccount.buildPersonAccount('fNameOne', 'lNameOne'));
            accountList.add(UthAccount.buildPersonAccount('fNameTwo', 'lNameTwo'));
            accountList.add(UthAccount.buildPersonAccount('fNameThree', 'lNameThree'));
            accountList.add(UthAccount.buildPersonAccount('fNameFour', 'lNameFour'));
        	insert accountList;

            Contact contactOne;
            Contact contactTwo;
            Contact contactThree;
            
            for(Contact contact : UthContact.getAll()){
                if(contact.LastName == 'lNameOne'){
                    contactOne = contact;
                } else if(contact.LastName == 'lNameTwo'){
                    contactTwo = contact;
                } else if(contact.LastName == 'lNameThree'){
                    contactThree = contact;
                }
            }
            
            YH_Property__c property = uthProperty.buildPropertyWithDesignAssumptions(
                PropertyDecorator.AUTHORITY_BARNSLEY,
                PropertyDecorator.HOUSINGPURPOSE_HOUSING_FOR_OLD_PEOPLE,
                PropertyDecorator.AUTHCODE_E08000038,
                PropertyDecorator.RENT_TYPE_INTERMEDIATE_RENT,
                PropertyDecorator.PRODUCT_TYPE_EXTRA_CARE
                );
            insert property;

            List<YH_Tenancy__c> tenancyList = new List<YH_Tenancy__c>();
            tenancyList.add(UthTenancy.build(property.Id, true, TenancyDecorator.TENANCY_TYPE_JOINT));
            tenancyList.add(UthTenancy.build(property.Id, true, TenancyDecorator.TENANCY_TYPE_SOLO));
            insert tenancyList;

            YH_Tenancy__c tenancyJoint;
            YH_Tenancy__c tenancySolo;

            for(YH_Tenancy__c tenancy : UthTenancy.getAll()){
                if(tenancy.YH_TenancyType__c == TenancyDecorator.TENANCY_TYPE_JOINT){
                    tenancyJoint = tenancy;
                }else if(tenancy.YH_TenancyType__c == TenancyDecorator.TENANCY_TYPE_SOLO){
                    tenancySolo = tenancy;
                }
            }

            List<Member__c> memberList = new List<Member__c>();
            memberList.add(UthMember.build(contactOne.Id, tenancyJoint.Id, MemberDecorator.TYPE_JOINT));
            memberList.add(UthMember.build(contactTwo.Id, tenancyJoint.Id, MemberDecorator.TYPE_JOINT));
            memberList.add(UthMember.build(contactThree.Id, tenancySolo.Id, MemberDecorator.TYPE_SOLO));
            insert memberList;

        	TriggerBase.clearBypass('Account');
            TriggerBase.clearBypass('Case');
    	}

        @isTest
        static void testBreachASBGenericCase(){
            String actualErrorMessage;
            Contact contactOne;
            Contact contactTwo;
            YH_Tenancy__c tenancyJoint;
            Case caseRecord;
            Case caseRecordForTest;
            Map<Id, List<Case>> result;
            List<Case> caseRecords = new List<Case>();
            
            System.runAs(UthUser.getBreachAndASBUser(UserInfo.getUserId())) {
                for(Contact contact : UthContact.getAll()){
                    if(contact.LastName == 'lNameOne'){
                        contactOne = contact;
                    } else if(contact.LastName == 'lNameTwo'){
                        contactTwo = contact;
                    } 
                }

                for(YH_Tenancy__c tenancy : UthTenancy.getAll()){
                    if(tenancy.YH_TenancyType__c == TenancyDecorator.TENANCY_TYPE_JOINT){
                        tenancyJoint = tenancy;
                    }
                }

                caseRecords.add(UthCase.buildBreachAndASBCaseWithTenancyAndReporter(contactOne.Id, tenancyJoint.Id, contactTwo.Id));
                caseRecords.add(UthCase.buildBreachAndASBCaseWithTenancyAndReporter(contactOne.Id, tenancyJoint.Id, contactTwo.Id));
                insert caseRecords;

                Case caseRecordWithClosedStatus = UthCase.buildBreachAndASBCaseWithTenancyAndReporter(contactOne.Id, tenancyJoint.Id, contactTwo.Id);
                insert caseRecordWithClosedStatus;
                caseRecordWithClosedStatus = UthCase.buildBreachAndASBCaseWithStatusClosed(caseRecordWithClosedStatus);
                update caseRecordWithClosedStatus;
                
                Test.startTest();
                    try {
                        caseRecordForTest = UthCase.buildBreachAndASBCaseWithTenancyAndReporter(contactOne.Id, tenancyJoint.Id, contactTwo.Id);
                        
                        CaseDuplicateCheckerService caseDuplicateCheckerService = new CaseDuplicateCheckerService();
                        result =  caseDuplicateCheckerService.getDuplicate(new List<Case>{caseRecordForTest});
                    } 
                    catch(Exception exp) {
                            actualErrorMessage = exp.getMessage();
                    }
        	    Test.stopTest();
            }

            Assert.areEqual(1, result.size(), 'Result size should be 1');
            Assert.areEqual(3, result.get(caseRecordForTest?.Id).size(), 'Duplicate case result list size should be 3');
    	}

        @isTest
        static void testGeneralEnquiryDuplicateCases() {
            Account account = UthAccount.build();
            insert account;

            Contact contactOne = UthContact.build(account.Id);
            Contact contactTwo = UthContact.build(account.Id);
            insert new List<Contact>{ contactOne, contactTwo };

            Case asbestosCaseOne = UthCase.buildGeneralEnquiryCaseByCaseType(contactOne.Id,CaseDecorator.CASE_TYPE_ASBESTOS_AND_LEGIONELLA);
            Case asbestosCaseTwo = UthCase.buildGeneralEnquiryCaseByCaseType(contactOne.Id,CaseDecorator.CASE_TYPE_ASBESTOS_AND_LEGIONELLA);

            Case recentlyClosedCase = UthCase.buildGeneralEnquiryCaseByCaseType(contactOne.Id,CaseDecorator.CASE_TYPE_ASBESTOS_AND_LEGIONELLA);
            recentlyClosedCase.Status = CaseDecorator.STATUS_STAGE_CLOSED;

            Case buildingServicesCase = UthCase.buildGeneralEnquiryCaseByCaseType(contactOne.Id,CaseDecorator.CASE_TYPE_BUILDING_SERVICES_ELECTRICAL);

            Case otherContactCase = UthCase.buildGeneralEnquiryCaseByCaseType(contactTwo.Id,CaseDecorator.CASE_TYPE_ASBESTOS_AND_LEGIONELLA);

            insert new List<Case>{
                asbestosCaseOne,
                asbestosCaseTwo,
                recentlyClosedCase,
                buildingServicesCase,
                otherContactCase
            };

            Case candidateCase = UthCase.buildGeneralEnquiryCaseByCaseType(contactOne.Id,CaseDecorator.CASE_TYPE_ASBESTOS_AND_LEGIONELLA);

            insert candidateCase;

            Test.startTest();

            Map<Id, List<Case>> duplicateCases =
                new CaseDupeCheckerBasedOnOpenAndClosedImpl().getDuplicate(
                    new List<Case>{ candidateCase },
                    CaseDecorator.RECORD_TYPE_ID_GENERAL_ENQUIRY,
                    CaseDecorator.CASE_TYPE_ASBESTOS_AND_LEGIONELLA
                );

            Test.stopTest();

            List<Case> duplicates = duplicateCases.get(candidateCase.Id);
            
            Assert.areEqual(3,duplicates.size(),'The duplicate list should include two matching open cases and one recently closed case.');            
            Set<Id> duplicateCaseIds = new Map<Id, Case>(duplicates).keySet();
            Assert.isTrue(duplicateCaseIds.contains(asbestosCaseOne.Id),'First matching open case should be returned.');
            Assert.isTrue(duplicateCaseIds.contains(asbestosCaseTwo.Id),'Second matching open case should be returned.');
            Assert.isTrue(duplicateCaseIds.contains(recentlyClosedCase.Id),'Recently closed matching case should be returned as a duplicate.');
            Assert.isFalse(duplicateCaseIds.contains(buildingServicesCase.Id),'A case with a different Case Type should not be returned.');
            Assert.isFalse(duplicateCaseIds.contains(otherContactCase.Id),'A case belonging to another Contact should not be returned.');
            Assert.isFalse(duplicateCaseIds.contains(candidateCase.Id),'The candidate case itself should not be returned as a duplicate.');
            Case returnedClosedCase = new Map<Id, Case>(duplicates).get(recentlyClosedCase.Id);
            Assert.areEqual(CaseDecorator.STATUS_STAGE_CLOSED,returnedClosedCase.Status,'The duplicate list should contain the recently closed case.');            

        }
}
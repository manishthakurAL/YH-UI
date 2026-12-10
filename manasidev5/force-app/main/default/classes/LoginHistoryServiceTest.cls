@IsTest
public class LoginHistoryServiceTest {
    @TestSetup
    static void setUpTestData(){
        Id roleId = UthUserRole.getUserRole(UserDecorator.ROLE_PLACE_MANAGER)?.Id;
        Id adminProfileId = UthProfile.getProfileUsingName(UserDecorator.PROFILE_SYSTEM_ADMINISTRATOR)[0]?.Id;
        User adminUser = UthUser.buildUser(roleId,adminProfileId,'fname1','lname1');
        insert adminUser;

        System.runAs(adminUser){
            UthCustomerPortalSettings.setDefaultValues();
            TriggerBase.bypass('Account');
            TriggerBase.bypass('YH_Tenancy__c');
            TriggerBase.bypass('Member__c');

                Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
                
                Date dobOne = Date.newInstance(1983, 06, 22);
                Date dobTwo = Date.newInstance(1982, 06, 22);
                insert new List<Account>{
                    UthAccount.buildPersonAccount('JamesOne', 'DoeOne', 'jamesdoeone7895728975982@randomemail.random', '07458256715', dobOne,'KR4 3RT'),
                    UthAccount.buildPersonAccount('JamesTwo', 'DoeTwo', 'jamesdoetwo6666666668876@randomemail.random', '07458256716', dobTwo,'KR4 3RT')
                };
                
                YH_Property__c property = UthProperty.buildPropertyWithAssetClass('Leeds',
                        PropertyDecorator.HOUSINGPURPOSE_GENERAL_NEEDS, 'E08000035', 
                        PropertyDecorator.RENT_TYPE_MARKET_RENT, PropertyDecorator.PRODUCT_TYPE_MARKETRENTAL,
                        '123 Test St', 'London', 'KR43RT',PropertyDecorator.FLAT_ASSET_CLASS);
                insert property;

                YH_Tenancy__c tenancy = UthTenancy.build(property.Id, true, TenancyDecorator.TENANCY_TYPE_JOINT);
        	    insert tenancy;

                List<Member__c> memberList = new List<Member__c>{
                    UthMember.buildWithNullOccupancyEndDate(UthContact.getContactByName('JamesOne', 'DoeOne')[0].Id,tenancy.Id,MemberDecorator.TYPE_JOINT),
                    UthMember.buildWithNullOccupancyEndDate(UthContact.getContactByName('JamesTwo', 'DoeTwo')[0].Id,tenancy.Id,MemberDecorator.TYPE_JOINT)
                };
                insert memberList;

                List<Contact> contacts = UthContact.getAll();

                List<User> userList = new List<User>{
                    UthUser.buildCommunityUser(contacts[0].Id, contacts[0].Email),
                    UthUser.buildCommunityUser(contacts[1].Id, contacts[1].Email)
                };
                insert userList;
            TriggerBase.clearBypass('Account');
            TriggerBase.clearBypass('YH_Tenancy__c');
            TriggerBase.clearBypass('Member__c');
        }
    }

    @isTest
    static void noPortalUserTest(){
        Id accountId = TriggerTestUtility.getFakeId(Account.SObjectType);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, 'mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_NO_PORTAL_USER, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_NO_PORTAL_USER');
        Assert.areEqual(UserLoginSessionDecorator.PORTAL_ACCOUNT_NOT_REGUSTERED, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be PORTAL_ACCOUNT_NOT_REGUSTERED');
        Assert.areEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should be null');
        Assert.areEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails, 'stageDetails should be null');
    }

    @isTest
    static void activeAccountFailedLoginNotLocked(){
        //Scenario 1: Active account - failed login - not locked
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        insert UthUserLoginSession.activeAccountFailedLoginNotLocked(userOneId, loginHistoryId, UserLoginSessionDecorator.STAGE1_AUTH_FAILED);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_LOGIN_FAIL, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_LOGIN_FAIL');
        Assert.areEqual('Active account - failed login - not locked', loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be PORTAL_ACCOUNT_NOT_REGUSTERED');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_FAIL, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Fail');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_LOGIN_FAIL, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be Login Fail');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void activeAccountLockedOutTooManyInvalidAttempts(){
        //Scenario 2 & 3: Active account - locked out - too many invalid attempts
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        insert UthUserLoginSession.activeAccountLockedOutTooManyInvalidAttempts(userOneId, loginHistoryId, UserLoginSessionDecorator.STAGE1_AUTH_LOCKED);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_LOGIN_FAIL, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_LOGIN_FAIL');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO2, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO2-3');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_FAIL, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Fail');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_LOGIN_FAIL, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be Login Fail');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void passwordResetCompleteLoggedInTrustedDevice(){
        // Scenario 4: Password reset complete - logged in - trusted device
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        AuthenticationToken__c authToken = UthAuthenticationToken.buildVerifiedRecord(userOneId, contacts[0].Email);
        insert authToken;
        CustomerTrustedDevice__c trustDevice = UthCustomerTrustedDevice.build(userOneId);
        insert trustDevice;
        insert UthUserLoginSession.activeAccountLockedOutTooManyInvalidAttempts(userOneId, loginHistoryId, authToken.Id, trustDevice.Id, UserLoginSessionDecorator.STAGE1_PASSWORD_RESET, UserLoginSessionDecorator.STAGE2_PASSWORD_RESET_MFA_SUCCESS);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_PASSWORD_RESET_COMPLETED, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_PASSWORD_RESET_COMPLETED');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO4, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO4');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_SUCCESS, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Success');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_USERNAMEPASSWORDNOTREQUIRED, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be Username password not required');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void passwordResetCompleteLoggedInDeviceNotTrusted(){
        // Scenario 5: Password reset complete - logged in - device not trusted
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        AuthenticationToken__c authToken = UthAuthenticationToken.buildVerifiedRecord(userOneId, contacts[0].Email);
        insert authToken;
        insert UthUserLoginSession.passwordResetCompleteLoggedInDeviceNotTrusted(userOneId, loginHistoryId, authToken.Id, UserLoginSessionDecorator.STAGE1_PASSWORD_RESET, UserLoginSessionDecorator.STAGE2_PASSWORD_RESET_MFA_SUCCESS);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_PASSWORD_RESET_COMPLETED, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_PASSWORD_RESET_COMPLETED');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO5, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO5');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_SUCCESS, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Success');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_USERNAMEPASSWORDNOTREQUIRED, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be Username password not required');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void passwordResetStartedNewPasswordNotSetAttemptedToSetTrustedDeviceUnsuccessful(){
        // Scenario 6: Password reset started - new password not set , attempted to set trusted device unsuccessful
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        AuthenticationToken__c authToken = UthAuthenticationToken.buildVerifiedRecord(userOneId, contacts[0].Email);
        insert authToken;
        CustomerTrustedDevice__c trustDevice = UthCustomerTrustedDevice.build(userOneId);
        insert trustDevice;
        insert UthUserLoginSession.passwordResetStartedNewPasswordNotSetAttemptedToSetTrustedDeviceUnsuccessful(userOneId, loginHistoryId, authToken.Id, trustDevice.Id, UserLoginSessionDecorator.STAGE1_PASSWORD_RESET, UserLoginSessionDecorator.STAGE2_PASSWORD_RESET_MFA_SUCCESS);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_PASSWORD_RESET_NOT_COMPLETED, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_PASSWORD_RESET_NOT_COMPLETED');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO6, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO6');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_SUCCESS, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Success');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_USERNAMEPASSWORDNOTREQUIRED, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be Username password not required');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void passwordResetInitiatedMFACompletedNewPasswordNotSet(){
        // Scenario 7: Password reset initiated - MFA completed - new password not set
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        AuthenticationToken__c authToken = UthAuthenticationToken.buildVerifiedRecord(userOneId, contacts[0].Email);
        insert authToken;
        insert UthUserLoginSession.passwordResetInitiatedMFACompletedNewPasswordNotSet(userOneId, loginHistoryId, authToken.Id, UserLoginSessionDecorator.STAGE1_PASSWORD_RESET, UserLoginSessionDecorator.STAGE2_PASSWORD_RESET_MFA_SUCCESS);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_PASSWORD_RESET_NOT_COMPLETED, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_PASSWORD_RESET_NOT_COMPLETED');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO7, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO7');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_SUCCESS, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Success');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_USERNAMEPASSWORDNOTREQUIRED, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be Username password not required');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void passwordResetInProgressMFACodeUnsuccessfulAndStillRequiredAccountLocked(){
        // Scenario 8: Password reset in progress - MFA code unsuccessful and still required - account locked
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        AuthenticationToken__c authToken = UthAuthenticationToken.buildLockedDueToMaxInvalidAttemptRecord(userOneId, contacts[0].Email);
        insert authToken;
        insert UthUserLoginSession.passwordResetInProgressMFACodeUnsuccessfulAndStillRequiredAccountLocked(userOneId, loginHistoryId, authToken.Id, UserLoginSessionDecorator.STAGE1_PASSWORD_RESET, UserLoginSessionDecorator.STAGE2_PASSWORD_RESET_MFA_LOCKED);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_PASSWORD_RESET_NOT_COMPLETED, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_PASSWORD_RESET_NOT_COMPLETED');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO8, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO8');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_FAIL, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Fail');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_USERNAMEPASSWORDNOTREQUIRED, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be Username password not required');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void passwordResetInProgressMFACodeNeededAccountNotLocked(){
        // Scenario 9: Password reset in progress - MFA code needed - account Not locked
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        AuthenticationToken__c authToken = UthAuthenticationToken.buildPendingRecord(userOneId, contacts[0].Email);
        insert authToken;
        insert UthUserLoginSession.passwordResetInProgressMFACodeNeededAccountNotLocked(userOneId, loginHistoryId, authToken.Id, UserLoginSessionDecorator.STAGE1_PASSWORD_RESET, UserLoginSessionDecorator.STAGE2_PASSWORD_RESET_MFA_FAILED);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_PASSWORD_RESET_NOT_COMPLETED, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_PASSWORD_RESET_NOT_COMPLETED');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO9, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO9');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_FAIL, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Fail');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_USERNAMEPASSWORDNOTREQUIRED, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be Username password not required');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void loginSuccessfulTrustedDevice(){
        // Scenario 10: Login successful - trusted device
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        CustomerTrustedDevice__c trustDevice = UthCustomerTrustedDevice.build(userOneId);
        insert trustDevice;
        insert UthUserLoginSession.loginSuccessfulTrustedDevice(userOneId, loginHistoryId, trustDevice.Id, UserLoginSessionDecorator.STAGE1_AUTH_SUCCESS, UserLoginSessionDecorator.STAGE2_BYPASS_TRUSTED);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_LOGIN_SUCCESS, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_LOGIN_SUCCESS');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO10, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO10');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_BYPASS, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Bypass');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_LOGIN_SUCCESS, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be LOGINSTAGE1OUTCOME_LOGIN_SUCCESS');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void loginSuccessfulNewlyTrustedDevice(){
        // Scenario 11: Login successful - newly trusted device
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        AuthenticationToken__c authToken = UthAuthenticationToken.buildVerifiedRecord(userOneId, contacts[0].Email);
        insert authToken;
        CustomerTrustedDevice__c trustDevice = UthCustomerTrustedDevice.build(userOneId);
        insert trustDevice;

        insert UthUserLoginSession.loginSuccessfulNewlyTrustedDevice(userOneId, loginHistoryId, authToken.Id, trustDevice.Id, UserLoginSessionDecorator.STAGE1_AUTH_SUCCESS, UserLoginSessionDecorator.STAGE2_MFA_SUCCESS);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_LOGIN_SUCCESS, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_LOGIN_SUCCESS');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO11, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO11');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_SUCCESS, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Success');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_LOGIN_SUCCESS, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be LOGINSTAGE1OUTCOME_LOGIN_SUCCESS');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void loginSuccessfulNoTrustedDevice(){
        // Scenario 12: Login successful - no trusted device
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        AuthenticationToken__c authToken = UthAuthenticationToken.buildVerifiedRecord(userOneId, contacts[0].Email);
        insert authToken;
        insert UthUserLoginSession.loginSuccessfulNoTrustedDevice(userOneId, loginHistoryId, authToken.Id, UserLoginSessionDecorator.STAGE1_AUTH_SUCCESS, UserLoginSessionDecorator.STAGE2_MFA_SUCCESS);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_LOGIN_SUCCESS, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_LOGIN_SUCCESS');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO12, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO12');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_SUCCESS, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Success');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_LOGIN_SUCCESS, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be LOGINSTAGE1OUTCOME_LOGIN_SUCCESS');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void loginUnsuccessfulOnUntrustedDeviceMFACodeFailedAccountLocked(){
        // Scenario 13: Login unsuccessful on untrusted device - MFA code failed - account locked
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        AuthenticationToken__c authToken = UthAuthenticationToken.buildLockedDueToMaxInvalidAttemptRecord(userOneId, contacts[0].Email);
        insert authToken;
        insert UthUserLoginSession.loginUnsuccessfulOnUntrustedDeviceMFACodeFailedAccountLocked(userOneId, loginHistoryId, authToken.Id, UserLoginSessionDecorator.STAGE1_AUTH_SUCCESS, UserLoginSessionDecorator.STAGE2_MFA_LOCKED);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_LOGIN_FAIL, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_LOGIN_FAIL');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO13, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO13');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_FAIL, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Fail');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_LOGIN_SUCCESS, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be LOGINSTAGE1OUTCOME_LOGIN_SUCCESS');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void loginUnsuccessfulOnUntrustedDeviceMFACodeNotCompletedAccountNotLocked(){
        // Scenario 14: Login unsuccessful on untrusted device - MFA code not completed - account Not locked
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        AuthenticationToken__c authToken = UthAuthenticationToken.buildPendingRecord(userOneId, contacts[0].Email);
        insert authToken;
        insert UthUserLoginSession.loginUnsuccessfulOnUntrustedDeviceMFACodeNotCompletedAccountNotLocked(userOneId, loginHistoryId, authToken.Id, UserLoginSessionDecorator.STAGE1_AUTH_SUCCESS, UserLoginSessionDecorator.STAGE2_MFA_PENDING);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_LOGIN_FAIL, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_LOGIN_FAIL');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO14, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO14');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_FAIL, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Fail');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_LOGIN_SUCCESS, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be LOGINSTAGE1OUTCOME_LOGIN_SUCCESS');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }

    @isTest
    static void passwordResetStartedMFACodeNotRequestedAccountNotLocked(){
        // Scenario 15: Password reset started - MFA code not requested - account Not locked
        Id accountId = UthAccount.getAllPersonAccount()[0].Id;
        List<Contact> contacts = UthContact.getAll();
        Id userOneId = UthUser.getUserUsingContactId(new List<Id>{contacts[0].Id})[0].Id;
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        insert UthUserLoginSession.passwordResetStartedMFACodeNotRequestedAccountNotLocked(userOneId, loginHistoryId, UserLoginSessionDecorator.STAGE1_PASSWORD_RESET);
        LoginHistoryService.LoginSessionResponse loginSessionResponse;

        Test.startTest();
            LoginHistoryService loginHistoryService = new LoginHistoryService(accountId);
            loginSessionResponse = loginHistoryService.getSessionData();
        Test.stopTest();

        Assert.areEqual(null, loginSessionResponse.message, ' mesage should be null');
        Assert.areEqual(1, loginSessionResponse.sessionsWrappers.size(), 'sessionsWrapper size should be 1');
        Assert.areEqual(UserLoginSessionDecorator.HEADER_PASSWORD_RESET_NOT_COMPLETED, loginSessionResponse.sessionsWrappers[0].header, 'Header should be HEADER_PASSWORD_RESET_NOT_COMPLETED');
        Assert.areEqual(UserLoginSessionDecorator.SCENARIO15, loginSessionResponse.sessionsWrappers[0].subHeader, 'Subheader should be SCENARIO15');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areEqual(2, loginSessionResponse.sessionsWrappers[0].stageDetails.size(), 'stageDetails size should be 2');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE2OUTCOME_MFA_FAIL, loginSessionResponse.sessionsWrappers[0].stageDetails[0].stageStatus, 'stageStatus should be MFA Fail');
        Assert.areEqual(UserLoginSessionDecorator.LOGINSTAGE1OUTCOME_USERNAMEPASSWORDNOTREQUIRED, loginSessionResponse.sessionsWrappers[0].stageDetails[1].stageStatus, 'stageStatus should be LOGINSTAGE1OUTCOME_USERNAMEPASSWORDNOTREQUIRED');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[0].activityLoginTime, 'activityLoginTime should not be null');
        Assert.areNotEqual(null, loginSessionResponse.sessionsWrappers[0].stageDetails[1].activityLoginTime, 'activityLoginTime should not be null');
    }
}
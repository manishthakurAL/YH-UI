@IsTest
public class UserLoginSessionServiceTest {
    @TestSetup
    static void setUpTestData(){
        Id roleId = UthUserRole.getUserRole(UserDecorator.ROLE_PLACE_MANAGER)?.Id;
        Id adminProfileId = UthProfile.getProfileUsingName(UserDecorator.PROFILE_SYSTEM_ADMINISTRATOR)[0]?.Id;
        User userOne = UthUser.buildUser(roleId, adminProfileId, 'fname1', 'lname1');
        insert userOne;
    }

    @isTest
    static void noArgConstructorCreatesNewSession(){
        Test.startTest();
            UserLoginSessionService service = new UserLoginSessionService();
        Test.stopTest();

        Assert.isNotNull(service.userLoginSession, 'userLoginSession should be initialised');
        Assert.isNull(service.userLoginSession.Id, 'userLoginSession should not be persisted yet');
    }

    @isTest
    static void loginHistoryConstructorLoadsExistingSession(){
        User userOne = [SELECT Id FROM User WHERE FirstName = 'fname1' AND LastName = 'lname1' LIMIT 1];
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        UserLoginSession__c existingSession = UthUserLoginSession.activeAccountFailedLoginNotLocked(userOne.Id, loginHistoryId, UserLoginSessionDecorator.STAGE1_AUTH_FAILED);
        insert existingSession;

        Test.startTest();
            UserLoginSessionService service = new UserLoginSessionService(loginHistoryId);
        Test.stopTest();

        Assert.areEqual(existingSession.Id, service.userLoginSession.Id, 'Existing record should be loaded');
        Assert.areEqual(userOne.Id, service.userLoginSession.User__c, 'User__c should match existing record');
        Assert.areEqual(loginHistoryId, service.userLoginSession.LoginHistoryID__c, 'LoginHistoryID__c should match existing record');
    }

    @isTest
    static void linkAndStatusMethodsChainAndSetFields(){
        User userOne = [SELECT Id FROM User WHERE FirstName = 'fname1' AND LastName = 'lname1' LIMIT 1];
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        AuthenticationToken__c authToken = UthAuthenticationToken.build(userOne.Id);
        insert authToken;
        CustomerTrustedDevice__c trustedDevice = UthCustomerTrustedDevice.build(userOne.Id);
        insert trustedDevice;

        Test.startTest();
            UserLoginSessionService service = new UserLoginSessionService()
                .linkUser(userOne.Id)
                .linkAuthenticationToken(authToken.Id)
                .linkCustomerTrustedDevice(trustedDevice.Id)
                .linkLoginHistory(loginHistoryId)
                .stage1Status(UserLoginSessionDecorator.STAGE1_AUTH_SUCCESS)
                .stage2Status(UserLoginSessionDecorator.STAGE2_MFA_SUCCESS)
                .userIsLocked()
                .userPasswordResetInitiated()
                .userPasswordResetCompleted();
        Test.stopTest();

        Assert.areEqual(userOne.Id, service.userLoginSession.User__c, 'User__c should be set');
        Assert.areEqual(authToken.Id, service.userLoginSession.AuthenticationToken__c, 'AuthenticationToken__c should be set');
        Assert.areEqual(trustedDevice.Id, service.userLoginSession.CustomerTrustedDevice__c, 'CustomerTrustedDevice__c should be set');
        Assert.areEqual(loginHistoryId, service.userLoginSession.LoginHistoryID__c, 'LoginHistoryID__c should be set');
        Assert.areEqual(UserLoginSessionDecorator.STAGE1_AUTH_SUCCESS, service.userLoginSession.Stage1AuthenticationStatus__c, 'Stage1AuthenticationStatus__c should be set');
        Assert.areEqual(UserLoginSessionDecorator.STAGE2_MFA_SUCCESS, service.userLoginSession.Stage2AuthenticationStatus__c, 'Stage2AuthenticationStatus__c should be set');
        Assert.isTrue(service.userLoginSession.IsUserLockedBySF__c, 'IsUserLockedBySF__c should be true');
        Assert.isTrue(service.userLoginSession.IsPasswordResetInitiated__c, 'IsPasswordResetInitiated__c should be true');
        Assert.isTrue(service.userLoginSession.IsPasswordResetCompleted__c, 'IsPasswordResetCompleted__c should be true');
    }

    @isTest
    static void createUserLoginSessionInsertsNewRecord(){
        User userOne = [SELECT Id FROM User WHERE FirstName = 'fname1' AND LastName = 'lname1' LIMIT 1];
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);

        Test.startTest();
            new UserLoginSessionService()
                .linkUser(userOne.Id)
                .linkLoginHistory(loginHistoryId)
                .createUserLoginSession();
        Test.stopTest();

        List<UserLoginSession__c> sessions = [SELECT Id, User__c, LoginHistoryID__c FROM UserLoginSession__c WHERE LoginHistoryID__c =: loginHistoryId];
        Assert.areEqual(1, sessions.size(), 'A new session record should have been created');
        Assert.areEqual(userOne.Id, sessions[0].User__c, 'User__c should be persisted');
    }

    @isTest
    static void createUserLoginSessionUpdatesExistingRecordViaUpsert(){
        User userOne = [SELECT Id FROM User WHERE FirstName = 'fname1' AND LastName = 'lname1' LIMIT 1];
        Id loginHistoryId = TriggerTestUtility.getFakeId(LoginHistory.SObjectType);
        UserLoginSession__c existingSession = UthUserLoginSession.build(userOne.Id, loginHistoryId);
        insert existingSession;

        Test.startTest();
            new UserLoginSessionService(loginHistoryId)
                .stage1Status(UserLoginSessionDecorator.STAGE1_AUTH_SUCCESS)
                .createUserLoginSession();
        Test.stopTest();

        List<UserLoginSession__c> sessions = [SELECT Id, Stage1AuthenticationStatus__c FROM UserLoginSession__c WHERE LoginHistoryID__c =: loginHistoryId];
        Assert.areEqual(1, sessions.size(), 'No duplicate record should have been created');
        Assert.areEqual(existingSession.Id, sessions[0].Id, 'The existing record should have been updated');
        Assert.areEqual(UserLoginSessionDecorator.STAGE1_AUTH_SUCCESS, sessions[0].Stage1AuthenticationStatus__c, 'Stage1AuthenticationStatus__c should be updated');
    }

    @isTest
    static void linkRecentLoginHistoryThrowsWhenNoLoginHistoryExists(){
        User userOne = [SELECT Id FROM User WHERE FirstName = 'fname1' AND LastName = 'lname1' LIMIT 1];
        Boolean exceptionThrown = false;

        Test.startTest();
            try{
                new UserLoginSessionService().linkRecentLoginHistory(userOne.Id);
            } catch(QueryException e){
                exceptionThrown = true;
            }
        Test.stopTest();

        Assert.isTrue(exceptionThrown, 'A QueryException should be thrown when no LoginHistory record exists for the user');
    }
}
@isTest
public with sharing class UthUserLoginSession {
    public static UserLoginSession__c build(Id userId, Id loginHistoryId){
        UserLoginSession__c userLoginSessionRecord = new UserLoginSession__c(
            User__c = userId,
            LoginHistoryID__c = loginHistoryId
        );
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c buildPassowrdReset(Id userId, Id loginHistoryId){
        UserLoginSession__c userLoginSessionRecord = build(userId, loginHistoryId);
        userLoginSessionRecord.IsPasswordResetInitiated__c = true;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c buildNonPassowrdReset(Id userId, Id loginHistoryId){
        UserLoginSession__c userLoginSessionRecord = build(userId, loginHistoryId);
        userLoginSessionRecord.IsPasswordResetInitiated__c = false;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c buildWithAuthTokenPasswordReset(Id userId, Id loginHistoryId, Id authTokenId){
        UserLoginSession__c userLoginSessionRecord = buildPassowrdReset(userId, loginHistoryId);
        userLoginSessionRecord.AuthenticationToken__c = authTokenId;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c buildWithAuthTokenNonPasswordReset(Id userId, Id loginHistoryId, Id authTokenId){
        UserLoginSession__c userLoginSessionRecord = buildNonPassowrdReset(userId, loginHistoryId);
        userLoginSessionRecord.AuthenticationToken__c = authTokenId;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c buildWithAuthAndTrustedPasswordReset(Id userId, Id loginHistoryId, Id authTokenId, Id trustedDevice){
        UserLoginSession__c userLoginSessionRecord = buildWithAuthTokenPasswordReset(userId, loginHistoryId, authTokenId);
        userLoginSessionRecord.CustomerTrustedDevice__c = trustedDevice;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c buildWithAuthAndTrustedNonPasswordReset(Id userId, Id loginHistoryId, Id authTokenId, Id trustedDevice){
        UserLoginSession__c userLoginSessionRecord = buildWithAuthTokenNonPasswordReset(userId, loginHistoryId, authTokenId);
        userLoginSessionRecord.CustomerTrustedDevice__c = trustedDevice;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c buildWithTrustedPasswordReset(Id userId, Id loginHistoryId, Id trustedDevice){
        UserLoginSession__c userLoginSessionRecord = buildPassowrdReset(userId, loginHistoryId);
        userLoginSessionRecord.CustomerTrustedDevice__c = trustedDevice;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c buildWithTrustedNonPasswordReset(Id userId, Id loginHistoryId, Id trustedDevice){
        UserLoginSession__c userLoginSessionRecord = buildNonPassowrdReset(userId, loginHistoryId);
        userLoginSessionRecord.CustomerTrustedDevice__c = trustedDevice;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c activeAccountFailedLoginNotLocked(Id userId, Id loginHistoryId, String stage1Status){
        UserLoginSession__c userLoginSessionRecord = buildNonPassowrdReset(userId, loginHistoryId);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c activeAccountLockedOutTooManyInvalidAttempts(Id userId, Id loginHistoryId, String stage1Status){
        UserLoginSession__c userLoginSessionRecord = buildNonPassowrdReset(userId, loginHistoryId);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        userLoginSessionRecord.IsUserLockedBySF__c = true;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c activeAccountLockedOutTooManyInvalidAttempts(Id userId, Id loginHistoryId, Id authTokenId, Id trustedDevice, String stage1Status, String stage2Status){
        UserLoginSession__c userLoginSessionRecord = buildWithAuthAndTrustedPasswordReset(userId, loginHistoryId, authTokenId, trustedDevice);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        userLoginSessionRecord.Stage2AuthenticationStatus__c = stage2Status;
        userLoginSessionRecord.PasswordResetStatus__c = UserLoginSessionDecorator.PASSWORDSET;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c passwordResetCompleteLoggedInDeviceNotTrusted(Id userId, Id loginHistoryId, Id authTokenId, String stage1Status, String stage2Status){
        UserLoginSession__c userLoginSessionRecord = buildWithAuthTokenPasswordReset(userId, loginHistoryId, authTokenId);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        userLoginSessionRecord.Stage2AuthenticationStatus__c = stage2Status;
        userLoginSessionRecord.PasswordResetStatus__c = UserLoginSessionDecorator.PASSWORDSET;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c passwordResetStartedNewPasswordNotSetAttemptedToSetTrustedDeviceUnsuccessful(Id userId, Id loginHistoryId, Id authTokenId, Id trustedDevice, String stage1Status, String stage2Status){
        UserLoginSession__c userLoginSessionRecord = buildWithAuthAndTrustedPasswordReset(userId, loginHistoryId, authTokenId, trustedDevice);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        userLoginSessionRecord.Stage2AuthenticationStatus__c = stage2Status;
        userLoginSessionRecord.PasswordResetStatus__c = UserLoginSessionDecorator.PASSWORDNOTSET;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c passwordResetInitiatedMFACompletedNewPasswordNotSet(Id userId, Id loginHistoryId, Id authTokenId, String stage1Status, String stage2Status){
        UserLoginSession__c userLoginSessionRecord = buildWithAuthTokenPasswordReset(userId, loginHistoryId, authTokenId);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        userLoginSessionRecord.Stage2AuthenticationStatus__c = stage2Status;
        userLoginSessionRecord.PasswordResetStatus__c = UserLoginSessionDecorator.PASSWORDNOTSET;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c passwordResetInProgressMFACodeUnsuccessfulAndStillRequiredAccountLocked(Id userId, Id loginHistoryId, Id authTokenId, String stage1Status, String stage2Status){
        UserLoginSession__c userLoginSessionRecord = buildWithAuthTokenPasswordReset(userId, loginHistoryId, authTokenId);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        userLoginSessionRecord.Stage2AuthenticationStatus__c = stage2Status;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c passwordResetInProgressMFACodeNeededAccountNotLocked(Id userId, Id loginHistoryId, Id authTokenId, String stage1Status, String stage2Status){
        UserLoginSession__c userLoginSessionRecord = buildWithAuthTokenPasswordReset(userId, loginHistoryId, authTokenId);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        userLoginSessionRecord.Stage2AuthenticationStatus__c = stage2Status;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c loginSuccessfulTrustedDevice(Id userId, Id loginHistoryId, Id trustedDevice, String stage1Status, String stage2Status){
        UserLoginSession__c userLoginSessionRecord = buildWithTrustedNonPasswordReset(userId, loginHistoryId, trustedDevice);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        userLoginSessionRecord.Stage2AuthenticationStatus__c = stage2Status;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c loginSuccessfulNewlyTrustedDevice(Id userId, Id loginHistoryId, Id authTokenId, Id trustedDevice, String stage1Status, String stage2Status){
        UserLoginSession__c userLoginSessionRecord = buildWithAuthAndTrustedNonPasswordReset(userId, loginHistoryId, authTokenId, trustedDevice);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        userLoginSessionRecord.Stage2AuthenticationStatus__c = stage2Status;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c loginSuccessfulNoTrustedDevice(Id userId, Id loginHistoryId, Id authTokenId, String stage1Status, String stage2Status){
        UserLoginSession__c userLoginSessionRecord = buildWithAuthTokenNonPasswordReset(userId, loginHistoryId, authTokenId);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        userLoginSessionRecord.Stage2AuthenticationStatus__c = stage2Status;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c loginUnsuccessfulOnUntrustedDeviceMFACodeFailedAccountLocked(Id userId, Id loginHistoryId, Id authTokenId, String stage1Status, String stage2Status){
        UserLoginSession__c userLoginSessionRecord = buildWithAuthTokenNonPasswordReset(userId, loginHistoryId, authTokenId);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        userLoginSessionRecord.Stage2AuthenticationStatus__c = stage2Status;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c loginUnsuccessfulOnUntrustedDeviceMFACodeNotCompletedAccountNotLocked(Id userId, Id loginHistoryId, Id authTokenId, String stage1Status, String stage2Status){
        UserLoginSession__c userLoginSessionRecord = buildWithAuthTokenNonPasswordReset(userId, loginHistoryId, authTokenId);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        userLoginSessionRecord.Stage2AuthenticationStatus__c = stage2Status;
        return userLoginSessionRecord;
    }

    public static UserLoginSession__c passwordResetStartedMFACodeNotRequestedAccountNotLocked(Id userId, Id loginHistoryId, String stage1Status){
        UserLoginSession__c userLoginSessionRecord = buildPassowrdReset(userId, loginHistoryId);
        userLoginSessionRecord.Stage1AuthenticationStatus__c = stage1Status;
        return userLoginSessionRecord;
    }

    public static List<UserLoginSession__c> getAll(){
        return Database.query('SELECT '+
                String.join(new List<String>(UserLoginSession__c.getSObjectType().getDescribe().fields.getMap().keySet()), ',')
                + ' FROM UserLoginSession__c ');
    }
}
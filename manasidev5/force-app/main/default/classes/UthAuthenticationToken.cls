@isTest
public with sharing class UthAuthenticationToken {
    public static AuthenticationToken__c build(Id userId){
        AuthenticationToken__c authenticationTokenRecord = new AuthenticationToken__c(
            User__c = userId,
            Method__c = AuthenticationTokenDecorator.METHOD_EMAIL
        );
        return authenticationTokenRecord;
    }

    public static AuthenticationToken__c buildPendingRecord(Id userId, String contactPoint){
        AuthenticationToken__c authenticationTokenRecord = build(userId);
        authenticationTokenRecord.NumberOfAttempts__c = 1;
        authenticationTokenRecord.NumberOfTimesOTPSent__c = 1;
        authenticationTokenRecord.ContactPoint__c = contactPoint;
        authenticationTokenRecord.ExpiresAt__c = DateTime.now().addMinutes(10);
        authenticationTokenRecord.Status__c = AuthenticationTokenDecorator.STATUS_PENDING;
        return authenticationTokenRecord;
    }

    public static AuthenticationToken__c buildLockedDueToMaxInvalidAttemptRecord(Id userId, String contactPoint){
        AuthenticationToken__c authenticationTokenRecord = build(userId);
        authenticationTokenRecord.NumberOfAttempts__c = 3;
        authenticationTokenRecord.NumberOfTimesOTPSent__c = 1;
        authenticationTokenRecord.ContactPoint__c = contactPoint;
        authenticationTokenRecord.ExpiresAt__c = DateTime.now().addMinutes(10);
        authenticationTokenRecord.LockedAt__c = DateTime.now().addMinutes(10);
        authenticationTokenRecord.Status__c = AuthenticationTokenDecorator.STATUS_LOCKED;
        return authenticationTokenRecord;
    }

    public static AuthenticationToken__c buildLockedDueToMaxReendRecord(Id userId, String contactPoint){
        AuthenticationToken__c authenticationTokenRecord = build(userId);
        authenticationTokenRecord.NumberOfAttempts__c = 1;
        authenticationTokenRecord.NumberOfTimesOTPSent__c = 5;
        authenticationTokenRecord.ContactPoint__c = contactPoint;
        authenticationTokenRecord.ExpiresAt__c = DateTime.now().addMinutes(10);
        authenticationTokenRecord.LockedAt__c = DateTime.now().addMinutes(10);
        authenticationTokenRecord.Status__c = AuthenticationTokenDecorator.STATUS_LOCKED;
        return authenticationTokenRecord;
    }

    public static AuthenticationToken__c buildVerifiedRecord(Id userId, String contactPoint){
        AuthenticationToken__c authenticationTokenRecord = build(userId);
        authenticationTokenRecord.NumberOfAttempts__c = 1;
        authenticationTokenRecord.NumberOfTimesOTPSent__c = 1;
        authenticationTokenRecord.ContactPoint__c = contactPoint;
        authenticationTokenRecord.ExpiresAt__c = DateTime.now().addMinutes(10);
        authenticationTokenRecord.VerifiedOn__c = DateTime.now().addMinutes(10);
        authenticationTokenRecord.Status__c = AuthenticationTokenDecorator.STATUS_VERIFIED;
        return authenticationTokenRecord;
    }

    public static List<AuthenticationToken__c> getAll(){
        return Database.query('SELECT '+
                String.join(new List<String>(AuthenticationToken__c.getSObjectType().getDescribe().fields.getMap().keySet()), ',')
                + ' FROM AuthenticationToken__c ');
    }

    public static AuthenticationToken__c  buildStatusLockedRec(){
        AuthenticationToken__c  AuthenticationTokenRecord = new AuthenticationToken__c (
            Status__c = AuthenticationTokenDecorator.STATUS_LOCKED
        );
        insert AuthenticationTokenRecord;
        return AuthenticationTokenRecord;
    }
     
    public static AuthenticationToken__c getAuthTknById(Id atId) {
        String query = 'SELECT ' +
                String.join(new List<String>(AuthenticationToken__c.getSObjectType().getDescribe().fields.getMap().keySet()), ',') +
                ' FROM AuthenticationToken__c WHERE Id = :atId';
        List<AuthenticationToken__c> results = Database.query(query);
        return results[0];
    }    
}
public with sharing class LoginHistoryService {

    private Id recordId;
    private String USER_NAME = '{{Name}}';
    private String DISPLAY_TEXT = 'Set new password for user {{Name}}';
    private String SECTION_TEXT = 'Manage Users';
    private String ACTION_TEXT = 'changedpassword';

    Id userLoginSessionIdResetNotCompleted;
    private User userRecord {
        get{
            List<User> users = [SELECT Id, Name 
                    FROM User 
                    WHERE ProfileId =: UserDecorator.PROFILE_CUSTOMER_COMMUNITY_PLUS_LOGIN_ID AND
                        AccountId =: this.recordId AND
                        IsActive = TRUE WITH SYSTEM_MODE LIMIT 1];
            this.userRecord = !users.isEmpty() ? users[0] : null;
            return this.userRecord;
        }
        private set;
    }

    private List<UserLoginSession__c> userLoginSessions {
        get{
            if(this.userLoginSessions == null){
                this.userLoginSessions = new List<UserLoginSession__c>([SELECT Id,
                    AuthenticationToken__c,
                    AuthenticationToken__r.LockedAt__c,
                    AuthenticationToken__r.ContactPoint__c,
                    AuthenticationToken__r.NumberOfAttempts__c,
                    AuthenticationToken__r.NumberOfTimesOTPSent__c,
                    AuthenticationToken__r.ResendLimitLocked__c,
                    AuthenticationToken__r.CreatedDate,
                    CustomerTrustedDevice__c,
                    LoginStage1Outcome__c,
                    LoginStage2Outcome__c,
                    JourneyType__c,
                    LoginJourneyStatus__c,
                    PasswordResetJourneyStatus__c,
                    CreatedDate,
                    User__c,
                    LoginHistoryID__c
                FROM UserLoginSession__c 
                WHERE User__r.AccountID =: this.recordId AND 
                    CreatedDate >=: this.historyTimeLineLimit
                    WITH USER_MODE 
                ORDER BY CreatedDate DESC]);
            }
            return this.userLoginSessions;
        }
        private set;
    }

    private Set<Id> loginHistoryId{
        get{
            if(this.loginHistoryId == null && !this.userLoginSessions.isEmpty()){
                this.loginHistoryId = new Set<Id>();
                for(UserLoginSession__c record : this.userLoginSessions){
                    this.loginHistoryId.add(record.LoginHistoryID__c);
                }
            }

            return this.loginHistoryId;
        }
        private set;
    }

    private Map<Id, LoginHistory> loginHistoryById {
        get{
            if(this.loginHistoryById == null && this.loginHistoryId != null && !this.loginHistoryId.isEmpty()){
                this.loginHistoryById = new Map<Id, LoginHistory>([SELECT Id,
                    SourceIp
                FROM LoginHistory
                WHERE Id IN : this.loginHistoryId
                WITH SYSTEM_MODE]);
            }

            return this.loginHistoryById;
        }
        private set;
    }

    private DateTime historyTimeLineLimit{
        get{
            if(this.historyTimeLineLimit == null){
                this.historyTimeLineLimit = DateTime.now().addDays(- this.customPortalSettings.loginHistoryDataLimitInDays);
            }
            return this.historyTimeLineLimit;
        }
        private set;
    }

    private Map<Id, SetupAuditTrail> setupAuditTrailById {
        get{
            if(this.setupAuditTrailById == null){
                this.setupAuditTrailById = new Map<Id, SetupAuditTrail>();
                DISPLAY_TEXT = DISPLAY_TEXT.replace(USER_NAME, this.userRecord.Name);
                for(SetupAuditTrail trail : [SELECT Id, Action, Display, Section, CreatedDate
                    FROM SetupAuditTrail 
                    WHERE Action =: ACTION_TEXT AND
                        CreatedById =: this.userRecord.Id AND
                        CreatedDate >=: this.historyTimeLineLimit
                        WITH SYSTEM_MODE
                    ORDER BY CreatedDate DESC]){
                    Boolean containsDisplayText = trail.Display.containsIgnoreCase(DISPLAY_TEXT);
                    if(trail.Section == SECTION_TEXT && containsDisplayText){
                        this.setupAuditTrailById.put(trail.Id, trail);
                    }
                }
            }
            return this.setupAuditTrailById;
        }
        private set;
    }

    public CustomerPortalSettingsDecorator customPortalSettings{
        get{
            if(this.customPortalSettings == null){
                this.customPortalSettings = new CustomerPortalSettingsDecorator();
            }
            return this.customPortalSettings; 
        }
        private set;
    }
    
    public LoginHistoryService(Id recordId) {
        this.recordId = recordId;
    }

    public LoginSessionResponse getSessionData(){
        LoginSessionResponse loginSessionResponse;
        Boolean queryAgain = false;
        List<UserLoginSession__c> userLoginSessionForAuditTrail = new List<UserLoginSession__c>();
        List<UserLoginSession__c> userLoginSessionToUpdate = new List<UserLoginSession__c>();
        List<PasswordResetUserLoginSession> passwordResetUserLoginSessions = new List<PasswordResetUserLoginSession>();
        
        if(this.userRecord == null){
            loginSessionResponse = new LoginSessionResponse(
                null,
                new List<SessionWrapper>{
                    buildSessionDataForNoPortalUser()
                }
            );
        }else if(this.userLoginSessions.isEmpty()){
            loginSessionResponse = new LoginSessionResponse(
                UserLoginSessionDecorator.NO_HISTORY_LAST3MONTHS,
                null
            );
        } else if(!this.userLoginSessions.isEmpty() && userRecord != null){
            for(UserLoginSession__c sessionRecord : this.userLoginSessions){
                if(sessionRecord.JourneyType__c == UserLoginSessionDecorator.JOURNEYTYPE_PASSWORDRESET && 
                    sessionRecord.PasswordResetJourneyStatus__c == UserLoginSessionDecorator.PASSWORDRESET_JOURNEYSTATUS){
                        userLoginSessionForAuditTrail.add(sessionRecord);
                        queryAgain = true;
                }
            }

            if(!userLoginSessionForAuditTrail.isEmpty()){
                for (Integer i = userLoginSessionForAuditTrail.size() - 1; i >= 0; i--) {
                    passwordResetUserLoginSessions.add(
                        new PasswordResetUserLoginSession(
                            userLoginSessionForAuditTrail[i],
                            i > 0 ? userLoginSessionForAuditTrail[i - 1] : null
                        )
                    );
                }

                for(PasswordResetUserLoginSession passwordResetUserLoginSessionRecord : passwordResetUserLoginSessions){
                    if(passwordResetUserLoginSessionRecord.nextRecentRecord == null){
                        if(!this.setupAuditTrailById.isEmpty() ){
                            if(passwordResetUserLoginSessionRecord.userLoginSessionRecord.CreatedDate <= this.setupAuditTrailById.values()[0].CreatedDate){
                                userLoginSessionToUpdate.add(new UserLoginSession__c(Id = passwordResetUserLoginSessionRecord.userLoginSessionRecord.Id, PasswordResetStatus__c = UserLoginSessionDecorator.PASSWORDSET));
                            } else {
                                if(passwordResetUserLoginSessionRecord.userLoginSessionRecord.CreatedDate <= System.now().addHours(-24)){
                                    userLoginSessionToUpdate.add(new UserLoginSession__c(Id = passwordResetUserLoginSessionRecord.userLoginSessionRecord.Id, PasswordResetStatus__c = UserLoginSessionDecorator.PASSWORDNOTSET));
                                } else {
                                    this.userLoginSessionIdResetNotCompleted = passwordResetUserLoginSessionRecord.userLoginSessionRecord.Id;
                                }
                            }
                        }
                    } else {
                        Datetime userLoginSessionRecordCreateDate = passwordResetUserLoginSessionRecord.userLoginSessionRecord.CreatedDate;
                        Datetime moreRecentRecordCreateDate = passwordResetUserLoginSessionRecord.nextRecentRecord.CreatedDate;
                        Boolean newPasswordSet = false;
                        for(SetupAuditTrail setupAuditTrailRecord : this.setupAuditTrailById.values()){
                            DateTime dt = setupAuditTrailRecord.CreatedDate;
                            if(dt > userLoginSessionRecordCreateDate && dt <= moreRecentRecordCreateDate){
                                newPasswordSet = true;
                            }
                        }

                        if(newPasswordSet) {
                            userLoginSessionToUpdate.add(new UserLoginSession__c(Id = passwordResetUserLoginSessionRecord.userLoginSessionRecord.Id, PasswordResetStatus__c = UserLoginSessionDecorator.PASSWORDSET));
                        } else {
                            userLoginSessionToUpdate.add(new UserLoginSession__c(Id = passwordResetUserLoginSessionRecord.userLoginSessionRecord.Id, PasswordResetStatus__c = UserLoginSessionDecorator.PASSWORDNOTSET));
                        }
                    }
                }

                if(!userLoginSessionToUpdate.isEmpty()){
                    new DmlHandler().updateUserLoginSessions(userLoginSessionToUpdate);
                }

                if(queryAgain){
                    this.userLoginSessions = null;
                }
            }
            
            if(!this.userLoginSessions.isEmpty()){
                List<SessionWrapper> sessionsWrappers = new List<SessionWrapper>();
                for(UserLoginSession__c sessionRecord : this.userLoginSessions){
                    SessionWrapper sessionWrapper = buildSessionData(sessionRecord);
                    sessionsWrappers.add(sessionWrapper);
                }

                loginSessionResponse = new LoginSessionResponse(
                    null,
                    sessionsWrappers
                );
            }
        }
        
        return loginSessionResponse;
    }

    private SessionWrapper buildSessionData(UserLoginSession__c sessionRecord){
        String header;
        if(UserLoginSessionDecorator.LOGIN_SUCCESS_SCENARIOS.contains(sessionRecord.LoginJourneyStatus__c) ){
            header = UserLoginSessionDecorator.HEADER_LOGIN_SUCCESS;
        } else if(UserLoginSessionDecorator.LOGIN_FAIL_SCENARIOS.contains(sessionRecord.LoginJourneyStatus__c) ){
            header = UserLoginSessionDecorator.HEADER_LOGIN_FAIL;
        } else if(UserLoginSessionDecorator.PASSWORD_RESET_COMPLETED_SCENARIOS.contains(sessionRecord.PasswordResetJourneyStatus__c) ){
            header = UserLoginSessionDecorator.HEADER_PASSWORD_RESET_COMPLETED;
        } else if(UserLoginSessionDecorator.PASSWORD_RESET_FAILED_SCENARIOS.contains(sessionRecord.PasswordResetJourneyStatus__c)){
            header = UserLoginSessionDecorator.HEADER_PASSWORD_RESET_NOT_COMPLETED;
        } else if(this.userLoginSessionIdResetNotCompleted != null && sessionRecord.Id == this.userLoginSessionIdResetNotCompleted){
            header = UserLoginSessionDecorator.HEADER_PASSWORD_RESET_NOT_COMPLETED;
        }

        String subHeader = sessionRecord.JourneyType__c == UserLoginSessionDecorator.JOURNEYTYPE_PASSWORDRESET ? sessionRecord.PasswordResetJourneyStatus__c : sessionRecord.LoginJourneyStatus__c;
        if(this.userLoginSessionIdResetNotCompleted != null && sessionRecord.Id == this.userLoginSessionIdResetNotCompleted){
            if(sessionRecord.CustomerTrustedDevice__c != null){
                subHeader = UserLoginSessionDecorator.PASSWORDRESETSTARTED_TRUSTED;
            } else {
                subHeader = UserLoginSessionDecorator.PASSWORDRESETSTARTED_NOTTRUSTED;
            }
        }

        DateTime stage1TimeLine = sessionRecord.CreatedDate;
        DateTime stage2TimeLine = sessionRecord.AuthenticationToken__c != null ? sessionRecord.AuthenticationToken__r.CreatedDate : sessionRecord.CreatedDate;
        List<StageDetail> stageDetails = new List<StageDetail>{
            new StageDetail(sessionRecord.LoginStage2Outcome__c, null, stage2TimeLine, null),
            new StageDetail(sessionRecord.LoginStage1Outcome__c, null, stage1TimeLine, null)
        };
        return new SessionWrapper(
            header,
            subHeader,
            sessionRecord.CreatedDate,
            stageDetails,
            buildDetailRow(subHeader, sessionRecord)
        );
    }

    private SessionWrapper buildSessionDataForNoPortalUser(){
        String header = UserLoginSessionDecorator.HEADER_NO_PORTAL_USER;
        String subHeader = UserLoginSessionDecorator.PORTAL_ACCOUNT_NOT_REGUSTERED;
        return new SessionWrapper(
            header, 
            subHeader, 
            null,
            null, 
            buildDetailRow(subHeader, null)
        );
    }

    private List<DetailRow> buildDetailRow(String subHeader, UserLoginSession__c sessionRecord){
        List<DetailRow> detailRows = new List<DetailRow>();
        if(UserLoginSessionDecorator.DETAILROW_RESOLUTIONMAP.containsKey(subHeader)){
            Map<String, String> resolutionMap = UserLoginSessionDecorator.DETAILROW_RESOLUTIONMAP.get(subHeader);
            for(String key : resolutionMap.keySet()){
                String value = resolutionMap.get(key);
                System.debug('YH LOGS subHeader = ' + subHeader);
                if(UserLoginSessionDecorator.FIELD_MAPPING_MERGE_FIELD_SCENARIOS.containsKey(subHeader)){
                    List<String> keySet = UserLoginSessionDecorator.FIELD_MAPPING_MERGE_FIELD_SCENARIOS.get(subHeader);
                    value = populateMergeFields(keySet, value, sessionRecord);
                }
                detailRows.add(new DetailRow(key, value));
            }
        }
        // Add IP Address from LoginHistory
        if(sessionRecord != null && sessionRecord.LoginHistoryID__c != null &&
           this.loginHistoryById.containsKey(sessionRecord.LoginHistoryID__c)){
            LoginHistory loginHistory = this.loginHistoryById.get(sessionRecord.LoginHistoryID__c);
            if(String.isNotBlank(loginHistory.SourceIp)){
                detailRows.add(new DetailRow( UserLoginSessionDecorator.IP_ADDRESS, loginHistory.SourceIp));
            }
        }
        return detailRows;
    }

    private String populateMergeFields(List<String> keySet, String value, UserLoginSession__c sessionRecord){

        for(String key : keySet){
            if(sessionRecord.AuthenticationToken__c != null){
                if(key == UserLoginSessionDecorator.MINUTES_LEFT_TO_UNLOCK && sessionRecord.AuthenticationToken__r.LockedAt__c != null){
                    String mergeValue = getUnlockStatus(sessionRecord.AuthenticationToken__r.LockedAt__c, customPortalSettings.coolOffPeriodInMinutes);
                    value = value.replace(key, mergeValue);
                }

                if(key == UserLoginSessionDecorator.DELIVERY_METHOD){
                    if(sessionRecord.AuthenticationToken__r.ContactPoint__c != null){
                        value = value.replace(key, sessionRecord.AuthenticationToken__r.ContactPoint__c);
                    }
                }

                if(key == UserLoginSessionDecorator.MFA_ATTEMPTS_REMAINING  && sessionRecord.AuthenticationToken__r.NumberOfAttempts__c != null){
                    String mergeValue = String.valueOf(customPortalSettings.maxOTPAttempts - sessionRecord.AuthenticationToken__r.NumberOfAttempts__c);
                    value = value.replace(key, mergeValue);
                }

                if(key == UserLoginSessionDecorator.MFA_RESEND_REMAINING && sessionRecord.AuthenticationToken__r.NumberOfTimesOTPSent__c != null){
                    String mergeValue = String.valueOf(customPortalSettings.resendOTPLimit - sessionRecord.AuthenticationToken__r.NumberOfTimesOTPSent__c);
                    value = value.replace(key, mergeValue);
                }

                if(key == UserLoginSessionDecorator.MINUTES_LEFT){
                    String mergeValue = getUnlockStatus(sessionRecord.AuthenticationToken__r.CreatedDate, 30);
                    value = value.replace(key, mergeValue);
                }
            } else {
                if(key == UserLoginSessionDecorator.LOGIN_MINUTES_LEFT_TO_UNLOCK){
                    String mergeValue = getUnlockStatus(sessionRecord.CreatedDate, 30);
                    value = value.replace(key, mergeValue);
                }
            }
        }
        return value;
    }
    
    public String getUnlockStatus(Datetime lockedAt, Integer coolOffPeriodInMinutes) {
        String Status;
        Decimal minutesRemaining = (lockedAt.addMinutes(coolOffPeriodInMinutes).getTime() - Datetime.now().getTime()) / 60000.0;

        if (minutesRemaining < 0) {
            Status = UserLoginSessionDecorator.ACCOUNT_STATUS;
        } else {
            status = String.valueOf(Math.round(minutesRemaining)) + ' mins';
        }
        return status;
    }


    public class PasswordResetUserLoginSession{
        UserLoginSession__c nextRecentRecord;
        UserLoginSession__c userLoginSessionRecord;
        
        public PasswordResetUserLoginSession(UserLoginSession__c userLoginSessionRecord, UserLoginSession__c nextRecentRecord){
            this.userLoginSessionRecord = userLoginSessionRecord;
            this.nextRecentRecord = nextRecentRecord;
        }
    }

    public class LoginSessionResponse{
        @testVisible String message;
        @testVisible List<SessionWrapper> sessionsWrappers;

        public LoginSessionResponse(String message, List<SessionWrapper> sessionsWrappers){
            this.message = message;
            this.sessionsWrappers = sessionsWrappers;
        }
    }

    public class SessionWrapper {
        @testVisible String header;
        @testVisible String subHeader;
        @testVisible Datetime activityLoginTime;
        @testVisible List<StageDetail> stageDetails;
        @testVisible List<DetailRow> detailRows;

        public SessionWrapper(String header, String subHeader, Datetime activityLoginTime, List<StageDetail> stageDetails, List<DetailRow> detailRows){
            this.header = header;
            this.subHeader = subHeader;
            this.activityLoginTime = activityLoginTime;
            this.stageDetails = stageDetails;
            this.detailRows = detailRows;
        }
    }

    public class StageDetail {
        @testVisible String stageStatus;
        @testVisible String stageSubStatus;
        @testVisible Datetime activityLoginTime;
        @testVisible Map<String, String> additionalInformation;

        public StageDetail(String stageStatus, String stageSubStatus, Datetime activityLoginTime, Map<String, String> additionalInformation){
            this.stageStatus = stageStatus;
            this.stageSubStatus = stageSubStatus;
            this.activityLoginTime = activityLoginTime;
            this.additionalInformation = additionalInformation;
        }
    }

    public class DetailRow {
        @testVisible String label;
        @testVisible String value;
        public DetailRow(String label, String value) {
            this.label = label;
            this.value = value;
        }
    }

    public without sharing class DmlHandler{
        public DmlHandler(){}

        public void updateUserLoginSessions(List<UserLoginSession__c> userLoginSessions){
            upsert AS SYSTEM userLoginSessions;
        }
    }
}
public without sharing class UserLoginSessionService {
    @testVisible 
    private Id loginHistoryId;
    
    public UserLoginSession__c userLoginSession{
        public get{
            if(this.userLoginSession == null){
                if(this.loginHistoryId != null){
                    List<UserLoginSession__c> userLoginSessionList = [SELECT Id, 
                            AuthenticationToken__c,
                            CustomerTrustedDevice__c,
                            IsPasswordResetCompleted__c,
                            IsPasswordResetInitiated__c,
                            IsUserFrozenBySF__c,
                            IsUserLockedBySF__c,
                            LoginHistoryID__c,
                            Stage1AuthenticationStatus__c,
                            Stage2AuthenticationStatus__c,
                            User__c
                        FROM UserLoginSession__c
                        WHERE LoginHistoryID__c =: this.loginHistoryId WITH SYSTEM_MODE LIMIT 1];
                    if(!userLoginSessionList.isEmpty()){
                        this.userLoginSession = userLoginSessionList[0];
                    } else{
                        this.userLoginSession = new userLoginSession__c();
                        this.userLoginSession.LoginHistoryID__c = this.loginHistoryId;
                    }
                } else {
                    this.userLoginSession = new userLoginSession__c();
                }
            }
            return this.userLoginSession;
        }
        private set;
    }
    
    public UserLoginSessionService() {
        this.userLoginSession = new userLoginSession__c();
    }

    public UserLoginSessionService(Id loginHistoryId) {
        this.loginHistoryId = loginHistoryId;
    }

    public UserLoginSessionService linkUser(Id userId) {
        this.userLoginSession.User__c = userId;
        return this;
    }

    public UserLoginSessionService linkAuthenticationToken(Id authenticationTokenId) {
        this.userLoginSession.AuthenticationToken__c = authenticationTokenId;
        return this;
    }

    public UserLoginSessionService linkCustomerTrustedDevice(Id customerTrustedDeviceId) {
        this.userLoginSession.CustomerTrustedDevice__c = customerTrustedDeviceId;
        return this;
    }

    public UserLoginSessionService linkLoginHistory(Id loginHistoryId) {
        this.userLoginSession.LoginHistoryID__c = loginHistoryId;
        return this;
    }

    public UserLoginSessionService linkRecentLoginHistory(Id userId) {
        LoginHistory loginHistory = [SELECT Id, LoginTime
                                                        FROM LoginHistory
                                                        WHERE UserId =: userId WITH SYSTEM_MODE ORDER BY LoginTime DESC LIMIT 1];
        this.userLoginSession.LoginHistoryID__c = loginHistory.Id;
        return this;
    }

    public UserLoginSessionService stage1Status(String stage1Status){
        this.userLoginSession.Stage1AuthenticationStatus__c = stage1Status;
        return this;
    }

    public UserLoginSessionService stage2Status(String stage2Status){
        this.userLoginSession.Stage2AuthenticationStatus__c = stage2Status;
        return this;
    }

    public UserLoginSessionService userIsLocked(){
        this.userLoginSession.IsUserLockedBySF__c = true;
        return this;
    }

    public UserLoginSessionService userPasswordResetInitiated(){
        this.userLoginSession.IsPasswordResetInitiated__c = true;
        return this;
    }

    public UserLoginSessionService userPasswordResetCompleted(){
        this.userLoginSession.IsPasswordResetCompleted__c = true;
        return this;
    }

    public UserLoginSessionService createUserLoginSession(){
        upsert AS SYSTEM this.userLoginSession LoginHistoryID__c;
        return this;
    }
}
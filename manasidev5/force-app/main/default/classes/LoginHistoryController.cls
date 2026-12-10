public with sharing class LoginHistoryController {

    @AuraEnabled 
    public static String getLoginActivity(Id recordId) {
        LoginHistoryService service = new LoginHistoryService(recordId);
        LoginHistoryService.LoginSessionResponse response = service.getSessionData();
        return JSON.serialize(response);
    }
}
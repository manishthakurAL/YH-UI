@isTest
private class LoginHistoryControllerTest {

    @isTest
    static void getLoginActivityPositiveTest() {
        Id accountId = TriggerTestUtility.getFakeId(Account.SObjectType);

        Test.startTest();
            String loginSessionResponse = LoginHistoryController.getLoginActivity(accountId);
        Test.stopTest();

        Assert.isNotNull(loginSessionResponse, 'A serialised response should be returned.');
    }
}
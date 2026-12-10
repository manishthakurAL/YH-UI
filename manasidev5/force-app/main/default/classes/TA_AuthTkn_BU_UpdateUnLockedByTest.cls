@IsTest
public class TA_AuthTkn_BU_UpdateUnLockedByTest {

    @IsTest
    static void testStatusChangeToUnlocked_setsUnlockedBy() {

        Id currentUserId = UthUser.createNonAdminUser(
            UserDecorator.ROLE_CUSTOMER_EXPERIENCE_MANAGER,
            UserDecorator.PROFILE_SYSTEM_ADMINISTRATOR
        );

        System.runAs(new User(Id = currentUserId)) {
            AuthenticationToken__c tokenRec = UthAuthenticationToken.buildStatusLockedRec();
            tokenRec.Status__c = AuthenticationTokenDecorator.STATUS_UNLOCK;
  
            Test.startTest();
            update tokenRec;
            Test.stopTest();

            AuthenticationToken__c updatedToken = UthAuthenticationToken.getAuthTknById(tokenRec.Id);

            System.assertEquals(AuthenticationTokenDecorator.STATUS_UNLOCK, updatedToken.Status__c);
            System.assertEquals(currentUserId, updatedToken.UnlockedBy__c);
        }
    }

    @IsTest
    static void testStatusNotUnlocked_doesNotSetUnlockedBy() {

        Id currentUserId = UthUser.createNonAdminUser(
            UserDecorator.ROLE_CUSTOMER_EXPERIENCE_MANAGER,
            UserDecorator.PROFILE_SYSTEM_ADMINISTRATOR
        );

        System.runAs(new User(Id = currentUserId)) {
            AuthenticationToken__c tokenRec = UthAuthenticationToken.buildStatusLockedRec();
            tokenRec.Status__c = AuthenticationTokenDecorator.STATUS_PENDING;
            update tokenRec;

            AuthenticationToken__c updatedToken = UthAuthenticationToken.getAuthTknById(tokenRec.Id);                                                  

            System.assertEquals(null, updatedToken.UnlockedBy__c);
        }
    }
}
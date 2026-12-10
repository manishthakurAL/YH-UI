@IsTest
public class TA_SMSMagicRequestEvent_AI_SendSMS_Test{
    @IsTest
    static void testAfterInsert_createsSMSHistory(){       
        Account account1 = UthAccount.buildPersonAccount();
        account1.PersonMobilePhone = '0734546478';
        insert account1;

		Contact contact1 = UthContact.getAll().get(0);
        
        SMSMagicRequestEvent__e smsEvent = new SMSMagicRequestEvent__e(
                ContactId__c = contact1.Id,
                Message__c = 'Hello Test User!',
                RequestedById__c = UserInfo.getUserId()
            );

        Test.startTest();
           	EventBus.Publish(smsEvent);
        Test.stopTest();

		List<smagicinteract__smsMagic__c> smsRecords = UthSMSMagic.getSMSRecords();
 
        System.assertEquals(1, smsRecords.size(), 'SMS record should have been created');
        smagicinteract__smsMagic__c sms = smsRecords[0];
        System.assertEquals(contact1.Id, sms.smagicinteract__Contact__c);
        System.assertEquals('Hello Test User!', sms.smagicinteract__SMSText__c);
        System.assertEquals(UserInfo.getUserId(), sms.RequestedBy__c);
        System.assertEquals(contact1.MobilePhone, sms.smagicinteract__PhoneNumber__c); 
        System.assertEquals(contact1.name, sms.smagicinteract__Name__c); 
    }
    
     @IsTest
    static void testAfterInsert_createsSMSHistoryWithTask() {

        Account account = UthAccount.buildPersonAccount();
        account.PersonMobilePhone = '0734546478';
        insert account;

        Contact contact = UthContact.getAll().get(0);
        WorkOrder workOrder = UthWorkOrder.create('ORCH01');
        ServiceAppointment serviceAppointment = UthServiceAppointment.create(workOrder.id);

        SMSMagicRequestEvent__e smsEvent = new SMSMagicRequestEvent__e(
            ContactId__c = contact.Id,
            Message__c = 'Hello Test User!',
            RequestedById__c = UserInfo.getUserId(),
            ServiceAppointment__c = serviceAppointment.Id
        );

        Test.startTest();
        	EventBus.Publish(smsEvent);
        Test.stopTest();
        
        List<smagicinteract__smsMagic__c> smsRecords = UthSMSMagic.getSMSRecords();
        System.assertEquals( 1, smsRecords.size(), 'SMS record should have been created' );
        smagicinteract__smsMagic__c sms = smsRecords[0];

        System.assertEquals(contact.Id,sms.smagicinteract__Contact__c);
        System.assertEquals('Hello Test User!',sms.smagicinteract__SMSText__c);
		System.assertEquals(UserInfo.getUserId(),sms.RequestedBy__c);
        System.assertEquals(contact.MobilePhone,sms.smagicinteract__PhoneNumber__c);
		System.assertEquals(contact.Name,sms.smagicinteract__Name__c);
        System.assertEquals(serviceAppointment.Id,sms.serviceappointment__c,'SMS History should be related to the Service Appointment');

        List<Task> taskRecords = UthTask.getAll();
        System.assertEquals(1,taskRecords.size(),'Task should have been created');
        Task smsTask = taskRecords[0];
        System.assertEquals('SMS: Yorkshire Housing Appointment Assistant Info URL ' +contact.Name,smsTask.Subject);
        System.assertEquals('Completed',smsTask.Status);
        System.assertEquals(Date.today(),smsTask.ActivityDate);
        System.assertEquals('Hello Test User!',smsTask.Description);
        System.assertEquals(sms.Id,smsTask.SMS__c,'Task should be linked to the SMS History record');
        System.assertEquals(serviceAppointment.Id,smsTask.WhatId,'Task should be related to the Service Appointment');
        System.assertEquals(contact.Id,smsTask.WhoId,'Task should be related to the Contact');
        System.assertEquals(UserInfo.getUserId(),smsTask.OwnerId);
    }

}
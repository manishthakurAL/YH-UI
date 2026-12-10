@isTest
public with sharing class TA_Member_AU_SynchPropertyAddrOnPATest {
    @TestSetup
    static void makeData(){
        TriggerBase.bypass('Account');
        TriggerBase.bypass('Contact');
        TriggerBase.bypass('Property');
        TriggerBase.bypass('Member');

        Account account1 = UthAccount.build();
        Account account2 = UthAccount.build();
        insert new List<Account>{account1, account2};

        Map<String, Object> contact1Values = new Map<String, Object>{
            'FirstName' => 'testContact',
            'LastName' => '1',
            'AccountId' => account1.Id
        };
        Map<String, Object> contact2Values = new Map<String, Object>{
            'FirstName' => 'testContact',
            'LastName' => '2',
            'AccountId' => account2.Id
        };

        Contact contact1 = UthContact.build(contact1Values);
        Contact contact2 = UthContact.build(contact2Values);
        insert new List<Contact>{contact1, contact2};

        YH_Property__c property1 = UthProperty.buildPropertyWithDesignAssumptions(PropertyDecorator.AUTHORITY_BARNSLEY,
            PropertyDecorator.HOUSINGPURPOSE_HOUSING_FOR_OLD_PEOPLE,
            PropertyDecorator.AUTHCODE_E08000038,
            PropertyDecorator.RENT_TYPE_INTERMEDIATE_RENT,
            PropertyDecorator.PRODUCT_TYPE_EXTRA_CARE
            );
        YH_Property__c property2 = UthProperty.buildPropertyWithDesignAssumptions(PropertyDecorator.AUTHORITY_BARNSLEY,
            PropertyDecorator.HOUSINGPURPOSE_HOUSING_FOR_OLD_PEOPLE,
            PropertyDecorator.AUTHCODE_E08000038,
            PropertyDecorator.RENT_TYPE_INTERMEDIATE_RENT,
            PropertyDecorator.PRODUCT_TYPE_EXTRA_CARE
            );
        insert new List<YH_Property__c>{property1, property2};

        YH_Tenancy__c tenancy1 = UthTenancy.build(property1.Id, true, TenancyDecorator.TENANCY_TYPE_SOLO);
        YH_Tenancy__c tenancy2 = UthTenancy.build(property1.Id, true, TenancyDecorator.TENANCY_TYPE_SOLO);
        YH_Tenancy__c tenancy3 = UthTenancy.build(property1.Id, true, TenancyDecorator.TENANCY_TYPE_SOLO);
        insert new List<YH_Tenancy__c>{tenancy1, tenancy2, tenancy3};

        Member__c member1 = UthMember.build(contact1.Id, tenancy1.Id, MemberDecorator.TYPE_SOLO, true);
        Member__c member2 = UthMember.build(contact2.Id, tenancy2.Id, MemberDecorator.TYPE_SOLO, true);
        Member__c member3 = UthMember.build(contact2.Id, tenancy3.Id, MemberDecorator.TYPE_SOLO, true);
        insert new List<Member__c>{member1, member2, member3};

        TriggerBase.clearBypass('Account');
        TriggerBase.clearBypass('Contact');
        TriggerBase.clearBypass('Property');
        TriggerBase.clearBypass('Member');
    }

    @isTest
    static void updateMemberWhereContactHasOneMemberLinked() {
        Contact aContact = UthContact.getContactByName('testContact','1')[0];
        Member__c aMember = UthMember.getMembersByContactId(aContact.Id)[0];

        aMember.SynchAddress__City__s = 'testCity1';
        aMember.SynchAddress__Street__s = 'testStreet1';
        aMember.SynchAddress__PostalCode__s = 'LS12AB';
        aMember.SynchPropertyAddressOnDeactivation__c = MemberDecorator.SYNCH_DEACTIVATION_TERMINATION;

        Test.startTest();
        aMember.IsActiveValue__c = false;
        update aMember;
        Test.stopTest();

        Contact updatedContact = UthContact.getAll()[0];
        String fullAddress = String.join(new List<String>{
            updatedContact.MailingStreet,
            updatedContact.MailingCity,
            updatedContact.MailingPostalCode,
            updatedContact.MailingCountry
        }, ' ');
        
        Assert.areEqual(true, fullAddress.contains('testCity1'), 'Contact mailing address should have been updated');
    }

    @isTest
    static void updateMemberWhereContactHasMultipleMembersLinked() {

        Contact aContact = UthContact.getContactByName('testContact','2')[0];

        List<Member__c> members = UthMember.getMembersByContactId(aContact.Id);
        Member__c member1 = members[0];
        Member__c member2 = members[1];
        member1.SynchAddress__City__s = 'testCity2';
        member1.SynchAddress__Street__s = 'testStreet2';
        member1.SynchAddress__PostalCode__s = 'LS23CD';
        member1.SynchPropertyAddressOnDeactivation__c = MemberDecorator.SYNCH_DEACTIVATION_TERMINATION;
        member2.SynchAddress__City__s = 'testCity3';
        member2.SynchAddress__Street__s = 'testStreet3';
        member2.SynchAddress__PostalCode__s = 'LS45EF';
        member2.SynchPropertyAddressOnDeactivation__c = MemberDecorator.SYNCH_DEACTIVATION_TERMINATION;
        
        update members;

        Test.startTest();
        member1.IsActiveValue__c = false;
        member2.IsActiveValue__c = false;
        
        update members;
        Test.stopTest();

        Contact updatedContact = UthContact.getContactByName('testContact','2')[0];
        String fullAddress = String.join(new List<String>{
            updatedContact.MailingStreet,
            updatedContact.MailingCity,
            updatedContact.MailingPostalCode,
            updatedContact.MailingCountry
        }, ' ');

        Boolean addressUpdatedCorrectly = fullAddress.contains('testCity2') || fullAddress.contains('testCity3');
        
        Assert.areEqual(true, addressUpdatedCorrectly, 'Contact mailing address should have been updated to either member address');
    }

    @isTest
    static void updateMemberWhereContactHasInvalidAddressLength() {
        Contact aContact = UthContact.getContactByName('testContact','1')[0];
        Member__c aMember = UthMember.getMembersByContactId(aContact.Id)[0];

        String testStreet = 'testStreet1testStreet1testStreet1testStreet1testStreet1testStreet1' +
                            'testStreet1testStreet1testStreet1testStreet1testStreet1testStreet1' +
                            'testStreet1testStreet1testStreet1testStreet1testStreet1testStreet1' +
                            'testStreet1testStreet1testStreet1testStreet1testStreet1te';
        String testCity = 'testCity1testCity1testCity1testCity1test';
        String testPostalCode = 'LS12ABLS12ABLS12****';

        aMember.SynchAddress__Street__s = testStreet;
        aMember.SynchAddress__City__s = testCity;
        aMember.SynchAddress__PostalCode__s = testPostalCode;
        aMember.SynchPropertyAddressOnDeactivation__c = MemberDecorator.SYNCH_DEACTIVATION_TERMINATION;

        Test.startTest();
        aMember.IsActiveValue__c = false;
        update aMember;
        Test.stopTest();

        Contact updatedContact = UthContact.getAll()[0];
        String fullAddress = testStreet + ', ' + testCity + ', ' + testPostalCode + ', United Kingdom';
        Integer MAX_ADDRESS_LENGTH = Contact.MailingAddress__c.getDescribe().getLength();
        
        Assert.areEqual(true, fullAddress.length() > MAX_ADDRESS_LENGTH, 'Test address should be longer than field limit to correctly test functionality, please amend test data.');
        Assert.areEqual(false, updatedContact.MailingAddress__c.contains('****'), 'Contact mailing address should have been truncated.');
    }
}
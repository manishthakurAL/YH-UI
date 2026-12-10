public with sharing class TA_Member_AU_SynchPropertyAddressOnPA implements TriggerAction.AfterUpdate{
    public static Integer ADDRESS_STREET_MAX { get { return 255; } }
    public static Integer ADDRESS_CITY_MAX { get { return 40; } }
    public static Integer ADDRESS_POSTALCODE_MAX { get { return 20; } }
    public static Integer MAX_ADDRESS_LENGTH = Contact.MailingAddress__c.getDescribe().getLength();

    public static void afterUpdate(List<Member__c> newMemberList, List<Member__c> oldMemberList) {
        Map<Id, Member__c> newMap = new Map<Id,Member__c>(newMemberList);
        Map<Id, Member__c> oldMap = new Map<Id,Member__c>(oldMemberList);
        Map<Id, Contact> contactsToUpdateMap = new Map<Id, Contact>();

        for(Member__c mem : newMap.values()){
            if(mem.IsActiveValue__c != oldMap.get(mem.Id).IsActiveValue__c 
                && (  (mem.IsActiveValue__c == true && !String.isBlank(mem.SynchPropertyAddressOnActivation__c)) 
                       || (mem.IsActiveValue__c == false && !String.isBlank(mem.SynchPropertyAddressOnDeactivation__c))
                   )
                && (
                        !String.isBlank(mem.SynchAddress__City__s)  ||
                        !String.isBlank(mem.SynchAddress__Street__s)  ||
                        !String.isBlank(mem.SynchAddress__PostalCode__s)
                   )
            ){
                Contact contactRec = contactsToUpdateMap.get(mem.Contact__c);
                if (contactRec == null) {
                    contactRec = new Contact(Id = mem.Contact__c);
                    contactsToUpdateMap.put(mem.Contact__c, contactRec);
                }

                String addressStreet = '';
                String addressCity = '';
                String addressPostalCode = '';

                if (!String.isBlank(mem.SynchAddress__Street__s)) {
                    addressStreet = mem.SynchAddress__Street__s.left(ADDRESS_STREET_MAX);
                } 
                if (!String.isBlank(mem.SynchAddress__City__s)) {
                    addressCity = mem.SynchAddress__City__s.left(ADDRESS_CITY_MAX);
                } 
                if (!String.isBlank(mem.SynchAddress__PostalCode__s)) {
                    addressPostalCode = mem.SynchAddress__PostalCode__s.left(ADDRESS_POSTALCODE_MAX);
                }

                contactRec.MailingCity = addressCity;
                contactRec.MailingStreet = addressStreet;
                contactRec.MailingPostalCode = addressPostalCode;
                contactRec.MailingCountry = 'United Kingdom';
                
                if(mem.SynchPropertyAddressOnDeactivation__c == MemberDecorator.SYNCH_DEACTIVATION_TERMINATION){
                    String forwardingAddress = '';
                    forwardingAddress = mem.SynchAddress__Street__s;
                    forwardingAddress += String.isNotBlank(forwardingAddress) ? ', ' + addressCity : '';
                    forwardingAddress += String.isNotBlank(forwardingAddress) ? ', ' + addressPostalCode : '';
                    forwardingAddress += String.isNotBlank(forwardingAddress) ? ', United Kingdom' : '';
                    if (forwardingAddress.length() > MAX_ADDRESS_LENGTH) {
                        forwardingAddress = forwardingAddress.left(MAX_ADDRESS_LENGTH);
                    }
                    contactRec.MailingAddress__c = forwardingAddress;
                }
            }
        }

        if(!contactsToUpdateMap.isEmpty()){
            Update contactsToUpdateMap.values();
        }
    }
}
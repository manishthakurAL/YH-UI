trigger AuthenticationTokenTrigger on AuthenticationToken__c (before update) {
        new MetadataTriggerHandler().run();
}
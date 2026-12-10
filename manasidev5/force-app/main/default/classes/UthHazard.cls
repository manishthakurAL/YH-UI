@isTest
public with sharing class UthHazard {
    public static Hazard__c buildHazard(Id caseId, String addStreet, String addCity, String addPostalCode){
        Hazard__c hazard = new Hazard__c();
        hazard.Case__c = caseId;
        hazard.Address__Street__s = addStreet;
        hazard.AddressStreet__c = addStreet;
        hazard.Address__City__s = addCity;
        hazard.AddressCity__c = addCity;
        hazard.Address__PostalCode__s = addPostalCode;
        hazard.AddressPostalCode__c = addPostalCode;
        return hazard;
    }

    

    public static List<Hazard__c> getAll(){
        return Database.query('SELECT '+
			String.join(new List<String>(Hazard__c.getSObjectType().getDescribe().fields.getMap().keySet()), ',') +
			' FROM Hazard__c WITH SYSTEM_MODE '
		);
    }
}
@isTest
public with sharing class UthServiceTerritory {
    
    public static ServiceTerritory build(string name, string territoryGroup, string ophId){
        return new ServiceTerritory(
            name = name,
            TerritoryGroup__c = territoryGroup,
            OperatingHoursId = ophId,
            IsActive = true
        );        
    }

    public static ServiceTerritory create(string name, string territoryGroup, string ophId){
        ServiceTerritory stRec = build(name, territoryGroup, ophId);
        insert stRec;
        return stRec;
    }

    public static List<ServiceTerritory> getAll(){
        return Database.query('SELECT '+
                String.join(new List<String>(ServiceTerritory.getSObjectType().getDescribe().fields.getMap().keySet()), ',')
                + ' FROM ServiceTerritory WITH SYSTEM_MODE');
    }
}
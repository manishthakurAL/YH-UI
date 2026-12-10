@isTest
public with sharing class UthWorkType {

    public static WorkType build(String name, String territoryGroup, Integer duration){
        return new WorkType(
            name = name,
            territoryGroup__c = territoryGroup,
            EstimatedDuration = duration
        );
    }

    public static WorkType create(String name, String territoryGroup, Integer duration){
        WorkType wtRec = build(name, territoryGroup, duration);
        insert wtRec;
        return wtRec;
    }
    
     public static WorkType build(String name, Integer duration, String ApplicableWorkPlan){
        return new WorkType(
            name = name,
            EstimatedDuration = duration,
            ApplicableWorkPlan__c = ApplicableWorkPlan
        );
    }

    public static WorkType create(String name, Integer duration, String ApplicableWorkPlan){
        WorkType wtRec = build(name, duration, ApplicableWorkPlan);
        insert wtRec;
        return wtRec;
    }

    public static WorkType buildWithDescription(String name, String territoryGroup, Integer duration, String description){
        WorkType wt = build(name, territoryGroup, duration);
        wt.Description = description;
        wt.Description__c = description;
        return wt;
    }

    public static List<WorkType> createWithDescriptions(Integer count,String territoryGroup,Integer duration) {
        List<WorkType> workTypes = new List<WorkType>();

        for (Integer i = 1; i <= count; i++) {
            String sorCode = 'SOR-' + String.valueOf(i).leftPad(3, '0');

            workTypes.add( buildWithDescription( sorCode, territoryGroup, duration, 'Test Description ' + i ) );
        }

        insert workTypes;
        return workTypes;
    } 
    
    public static WorkType getAll( String SORCode){
    return Database.query('SELECT '+
            String.join(new List<String>(WorkType.getSObjectType().getDescribe().fields.getMap().keySet()), ',')
            + ' FROM WorkType WHERE name = :SORCode Order By name ASC');
    }
}
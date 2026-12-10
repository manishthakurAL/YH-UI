@isTest
public with sharing class UthCaseMilestone {

    public static CaseMilestone build(String milestoneName, Boolean isViolated){
    return (CaseMilestone)JSON.deserialize(
            '{"IsViolated":' + String.valueOf(isViolated).toLowerCase() +
            ',"MilestoneType":{"Name":"' + milestoneName + '"}}',
            CaseMilestone.class
        );
    }
    
    public static List<CaseMilestone> getByMilestoneName(String milestoneName){
        return Database.query('SELECT '+
			String.join(new List<String>(CaseMilestone.getSObjectType().getDescribe().fields.getMap().keySet()), ',') +
			' FROM CaseMilestone ' + 
            ' WHERE MilestoneType.Name = \''+milestoneName+'\'' +
			' ORDER BY Id'
		);
    }
    
    public static List<CaseMilestone> getAllByCaseId(String caseId){
        return Database.query('SELECT '+
			String.join(new List<String>(CaseMilestone.getSObjectType().getDescribe().fields.getMap().keySet()), ',') +
			' FROM CaseMilestone ' + 
            ' WHERE CaseId =: caseId'+
			' ORDER BY Id'
		);
    }

    public static void deliverMilestoneEvents(Integer noOfDeliveries){
        for (Integer i = 0; i < noOfDeliveries; i++) {
            Test.getEventBus().deliver();
        }
    }

    public static Map<String, CaseMilestone> getByCaseIdKeyedByMilestoneName(Id caseId){
        Map<String, CaseMilestone> caseMilestonesByName = new Map<String, CaseMilestone>();
        for (CaseMilestone caseMilestone : [SELECT Id, MilestoneType.Name, StartDate, TargetDate, IsCompleted, CompletionDate
                                            FROM CaseMilestone
                                            WHERE CaseId = :caseId]) {
            caseMilestonesByName.put(caseMilestone.MilestoneType.Name, caseMilestone);
        }
        return caseMilestonesByName;
    }

}
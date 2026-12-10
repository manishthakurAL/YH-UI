public with sharing class TA_Case_BU_CalculateAwaabsLawHazardSLA implements TriggerAction.BeforeUpdate{
    
    public void beforeUpdate(List<Case> newList, List<Case> oldList){
        (new AwaabsLawHazardSLACalculationService()).calculateSLADates(newList, new Map<Id, Case>(oldList));
    }
}
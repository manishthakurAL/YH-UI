public with sharing class TA_Case_BI_CalculateAwaabsLawHazardSLA implements TriggerAction.BeforeInsert{
    public void beforeInsert(List<Case> newList){
        (new AwaabsLawHazardSLACalculationService()).calculateSLADates(newList, null);
    }
}
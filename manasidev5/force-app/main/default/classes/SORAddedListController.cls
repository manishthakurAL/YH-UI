public with sharing class SORAddedListController {
    @AuraEnabled(cacheable=true)
    public static Map<String, String> getSorDescriptions(List<String> sorCodes) {
        return new WorkTypeService().getDescriptionsByCodes(sorCodes);
    }
}
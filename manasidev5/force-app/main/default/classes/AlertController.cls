public with sharing class AlertController {

    @TestVisible
    private static Map<String, List<AlertConfig__mdt>> configsByViewType = new Map<String, List<AlertConfig__mdt>>();

    @AuraEnabled(cacheable=true)
    public static List<AlertConfig__mdt> getAllConfigs(String viewType) {
        if (!configsByViewType.containsKey(viewType)) {
            configsByViewType.put(viewType, queryConfigs(viewType));
        }
        return configsByViewType.get(viewType);
    }

    private static List<AlertConfig__mdt> queryConfigs(String viewType) {
        List<AlertConfig__mdt> config;
        if(viewType != null){
            config = [SELECT Id, DeveloperName, Label, Category__c, GroupOrder__c, GroupIcon__c, GroupName__c, HideSubGroup__c, IsVisibleToFSDispatchers__c, IsVisibleToFSResource__c,
                        ShowNotesToFSDispatchers__c, ShowNotesToFSResource__c, SubCategory__c, SubCategoryDisplayText__c, SubGroupIcon__c,
                        SubGroupOrder__c, Type__c, UIType__c
                    FROM AlertConfig__mdt
                    WHERE UIType__c = :viewType
                    ORDER BY GroupOrder__c];
        } else {
            config = new List<AlertConfig__mdt>();
        }
        return config;
    }
}
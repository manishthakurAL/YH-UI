public with sharing class AwaabsHazardCaseService {
    private Map<Id, Date> closedDateByCaseId;

    private List<Alert__c> openAlertsOnClosedCases {
        get {
            if (this.openAlertsOnClosedCases == null) {
                this.openAlertsOnClosedCases = new List<Alert__c>();
                if (!this.closedDateByCaseId.isEmpty()) {
                    this.openAlertsOnClosedCases = [
                        SELECT Id, Case__c
                        FROM Alert__c
                        WHERE Case__c IN :this.closedDateByCaseId.keySet()
                            AND Type__c = :AlertDecorator.TYPE_TENANCY
                            AND Category__c = :AlertDecorator.CATEGORY_AWAABS_LAW_HAZARD
                            AND SubCategory__c = :AlertDecorator.SUB_CATEGORY_AWAABS_HOUSEHOLD_VULNERABILITIES
                            AND IsActive__c = true
                            AND EndDate__c = null
                        WITH SYSTEM_MODE
                    ];
                }
            }
            return this.openAlertsOnClosedCases;
        }
        set;
    }

    public AwaabsHazardCaseService(Map<Id, Date> closedDateByCaseId) {
        this.closedDateByCaseId = closedDateByCaseId;
    }

    public void endHouseholdVulnerabilitiesAlerts() {
        if (!this.openAlertsOnClosedCases.isEmpty()) {
            for (Alert__c alert : this.openAlertsOnClosedCases) {
                alert.EndDate__c = this.closedDateByCaseId.get(alert.Case__c);
            }
            BypassFlowHandler.bypassFlow(AlertDecorator.BTF_ALERT_CREATE_UPDATE_VALIDATION_FLOW_NAME);
            new SystemModeAlertWriter().updateAlerts(this.openAlertsOnClosedCases);
            BypassFlowHandler.clearBypassFlow(AlertDecorator.BTF_ALERT_CREATE_UPDATE_VALIDATION_FLOW_NAME);
        }
    }

    private without sharing class SystemModeAlertWriter {
        private void updateAlerts(List<Alert__c> alerts) {
            Database.update(alerts, AccessLevel.SYSTEM_MODE);
        }
    }
}
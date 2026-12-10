public with sharing class ManageAlertRiskAssessmentImpl implements IManageAlertInterface {
    private static final String RECEIVED_DATE_FORMAT = 'dd/MM/yyyy';
    private static final String VULNERABILITY_SEPARATOR = '\n\u2022 ';

    private Map<Id, RiskAssessment__c> latestRiskAssessmentByCaseId = new Map<Id, RiskAssessment__c>();

    private Map<Id, Alert__c> householdVulnerabilitiesAlertByCaseId {
        get {
            if (this.householdVulnerabilitiesAlertByCaseId == null) {
                this.householdVulnerabilitiesAlertByCaseId = new Map<Id, Alert__c>();
                if (!this.latestRiskAssessmentByCaseId.isEmpty()) {
                    for (Alert__c alert : [
                        SELECT Id, Case__c, EndDate__c
                        FROM Alert__c
                        WHERE Case__c IN :this.latestRiskAssessmentByCaseId.keySet()
                            AND Type__c = :AlertDecorator.TYPE_TENANCY
                            AND Category__c = :AlertDecorator.CATEGORY_AWAABS_LAW_HAZARD
                            AND SubCategory__c = :AlertDecorator.SUB_CATEGORY_AWAABS_HOUSEHOLD_VULNERABILITIES
                        WITH SYSTEM_MODE
                        ORDER BY CreatedDate ASC, Id ASC
                    ]) {
                        this.householdVulnerabilitiesAlertByCaseId.put(alert.Case__c, alert);
                    }
                }
            }
            return this.householdVulnerabilitiesAlertByCaseId;
        }
        set;
    }

    public void setUpAlerts(List<SObject> newList, List<SObject> oldList) {
        Map<Id, RiskAssessment__c> oldMap = (oldList != null) ? new Map<Id, RiskAssessment__c>((List<RiskAssessment__c>) oldList) : new Map<Id, RiskAssessment__c>();
        for (RiskAssessment__c riskAssessment : (List<RiskAssessment__c>) newList) {
            RiskAssessment__c oldRiskAssessment = oldMap.get(riskAssessment.Id);
            if (riskAssessment.CaseRecordTypeId__c == String.valueOf(CaseDecorator.RECORD_TYPE_ID_AWAABSLAW_HAZARD)
                    && riskAssessment.Status__c == RiskAssessmentDecorator.STATUS_SUBMITTED
                    && oldRiskAssessment.Status__c == RiskAssessmentDecorator.STATUS_DRAFT) {
                this.latestRiskAssessmentByCaseId.put(riskAssessment.Case__c, riskAssessment);
            }
        }

        if (!this.latestRiskAssessmentByCaseId.isEmpty()) {
            manageHouseholdVulnerabilitiesAlerts();
        }
    }

    private void manageHouseholdVulnerabilitiesAlerts() {
        List<Alert__c> alertsToUpsert = new List<Alert__c>();
        for (Id caseId : this.latestRiskAssessmentByCaseId.keySet()) {
            RiskAssessment__c riskAssessment = this.latestRiskAssessmentByCaseId.get(caseId);
            Boolean hasVulnerabilities = riskAssessment.HouseholdVulnerabilitiesReported__c != RiskAssessmentDecorator.HOUSEHOLD_VULNERABILITIES_NONE;
            Alert__c alert = this.householdVulnerabilitiesAlertByCaseId.get(caseId);

            if (alert == null && hasVulnerabilities && String.isNotBlank(riskAssessment.CaseTenancyId__c) && riskAssessment.CaseOriginalReceivedDateTime__c != null) {
                alert = buildHouseholdVulnerabilitiesAlert(riskAssessment);
            }

            if (alert != null) {
                alert.Notes__c = buildNotes(riskAssessment);
                alert.EndDate__c = hasVulnerabilities ? null : getDateCompleted(riskAssessment);
                alertsToUpsert.add(alert);
            }
        }
        if (!alertsToUpsert.isEmpty()) {
            BypassFlowHandler.bypassFlow(AlertDecorator.BTF_ALERT_CREATE_UPDATE_VALIDATION_FLOW_NAME);
            new SystemModeAlertWriter().upsertAlerts(alertsToUpsert);
            BypassFlowHandler.clearBypassFlow(AlertDecorator.BTF_ALERT_CREATE_UPDATE_VALIDATION_FLOW_NAME);
        }
    }

    private Alert__c buildHouseholdVulnerabilitiesAlert(RiskAssessment__c riskAssessment) {
        return new Alert__c(
            Type__c = AlertDecorator.TYPE_TENANCY,
            Category__c = AlertDecorator.CATEGORY_AWAABS_LAW_HAZARD,
            SubCategory__c = AlertDecorator.SUB_CATEGORY_AWAABS_HOUSEHOLD_VULNERABILITIES,
            Tenancy__c = Id.valueOf(riskAssessment.CaseTenancyId__c),
            Case__c = riskAssessment.Case__c,
            StartDate__c = riskAssessment.CaseOriginalReceivedDateTime__c.date()
        );
    }

    private String buildNotes(RiskAssessment__c riskAssessment) {
        DateTime receivedDateTime = riskAssessment.CaseOriginalReceivedDateTime__c;
        return String.format(Label.AwaabsHazardHouseholdVulnerabilitiesAlertNotes, new List<Object>{
            receivedDateTime == null ? '' : receivedDateTime.format(RECEIVED_DATE_FORMAT),
            riskAssessment.CaseNumber__c,
            nullToEmpty(riskAssessment.HazardType__c),
            nullToEmpty(riskAssessment.HazardSubType__c),
            String.join(getVulnerabilities(riskAssessment), VULNERABILITY_SEPARATOR)
        });
    }

    private Date getDateCompleted(RiskAssessment__c riskAssessment) {
        return riskAssessment.Dateriskassessmentcompleted__c != null ? riskAssessment.Dateriskassessmentcompleted__c : Date.today();
    }

    private List<String> getVulnerabilities(RiskAssessment__c riskAssessment) {
        List<String> vulnerabilities = new List<String>();
        if (String.isNotBlank(riskAssessment.HouseholdVulnerabilities__c)) {
            for (String vulnerability : riskAssessment.HouseholdVulnerabilities__c.split(';')) {
                vulnerabilities.add(vulnerability.trim());
            }
        }
        return vulnerabilities;
    }

    private String nullToEmpty(String value) {
        return value == null ? '' : value;
    }

    private without sharing class SystemModeAlertWriter {
        private void upsertAlerts(List<Alert__c> alerts) {
            Database.upsert(alerts, AccessLevel.SYSTEM_MODE);
        }
    }
}
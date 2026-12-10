public with sharing class WorkTypeService {

    public Map<String, String> getDescriptionsByCodes(List<String> sorCodes) {
        return new WithoutSharingLookup().getDescriptionsByCodes(sorCodes);
    }

    private without sharing class WithoutSharingLookup {
        private Map<String, String> getDescriptionsByCodes(List<String> sorCodes) {
            Map<String, String> descriptionsByCode = new Map<String, String>();

            Set<String> codes = new Set<String>();
            for (String sorCode : sorCodes) {
                if (!String.isBlank(sorCode)) {
                    codes.add(sorCode);
                }
            }

            if (!codes.isEmpty()) {
                for (WorkType workType : [
                    SELECT Name, Description
                    FROM WorkType
                    WHERE Name IN :codes
                    WITH SYSTEM_MODE
                ]) {
                    if (!descriptionsByCode.containsKey(workType.Name)) {
                        descriptionsByCode.put(workType.Name, workType.Description);
                    }
                }
            }

            return descriptionsByCode;
        }
    }
}
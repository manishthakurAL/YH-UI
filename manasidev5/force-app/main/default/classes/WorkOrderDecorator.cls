public class WorkOrderDecorator {
    public static final String STATUS_CANCELED = 'Canceled';
    public static final String STATUS_COMPLETED = 'Completed';
    public static final String STATUS_NOTCOMPLETED = 'Cannot Complete';
    public static final String STATUS_CLOSED = 'Closed';
    public static final String STATUS_CATEGORY_CANCELED = 'Canceled';
    public static final String STATUS_NEW = 'New';
    public static final String STATUS_IN_PROGRESS = 'In Progress';
    public static final String STATUS_ON_HOLD = 'On Hold';
    public static final Set<String> CLOSED_JOB_STATUS = new Set<String>{WorkOrderDecorator.STATUS_CATEGORY_CANCELED, WorkOrderDecorator.STATUS_NOTCOMPLETED, WorkOrderDecorator.STATUS_COMPLETED, WorkOrderDecorator.STATUS_CLOSED};
    public static final List<String> OPEN_STATUSES_CATEGORTIES =  new List<String>{
            WorkOrderDecorator.STATUS_NEW,
            WorkOrderDecorator.STATUS_IN_PROGRESS,
            WorkOrderDecorator.STATUS_ON_HOLD

    };
    public static final String JOB_STATUS_ISSUED = 'Issued';
    public static final String JOB_STATUS_NOT_ISSUED = 'Not Issued';
        public static String JOB_ISSUED_STATUS_FIELD{
                get{
                        if(JOB_ISSUED_STATUS_FIELD == null){
                                JOB_ISSUED_STATUS_FIELD  = WorkOrder.JobIssueStatus__c.getDescribe().getName();
                        }
                        return JOB_ISSUED_STATUS_FIELD;
                }
                set;
        }

        public static String ORCHARD_JOB_NUMBER_FIELD{
                get{
                        if(ORCHARD_JOB_NUMBER_FIELD == null){
                                ORCHARD_JOB_NUMBER_FIELD  = WorkOrder.OrchardJobNumber__c.getDescribe().getName();
                        }
                        return ORCHARD_JOB_NUMBER_FIELD;
                }
                set;
        }

        public static String ACCESS_FIELD{
                get{
                        if(ACCESS_FIELD == null){
                                ACCESS_FIELD  = WorkOrder.Access__c.getDescribe().getName();
                        }
                        return ACCESS_FIELD;
                }
                set;
        }

        public static String JOB_PHONE_NUMBER_FIELD {
                get {
                        if (JOB_PHONE_NUMBER_FIELD == null) {
                        JOB_PHONE_NUMBER_FIELD = WorkOrder.JobPhoneNumber__c.getDescribe().getName();
                        }
                        return JOB_PHONE_NUMBER_FIELD;
                }
                set;
        }

        public static String SUBJECT_FIELD {
                get {
                        if (SUBJECT_FIELD == null) {
                        SUBJECT_FIELD = WorkOrder.Subject.getDescribe().getName();
                        }
                        return SUBJECT_FIELD;
                }
                set;
        }

        public static String JOB_LOCATION_FIELD {
                get {
                        if (JOB_LOCATION_FIELD == null) {
                        JOB_LOCATION_FIELD = WorkOrder.JobLocation__c.getDescribe().getName();
                        }
                        return JOB_LOCATION_FIELD;
                }
                set;
        }

        public static String MAIN_TRADE_FIELD {
                get {
                        if (MAIN_TRADE_FIELD == null) {
                        MAIN_TRADE_FIELD = WorkOrder.MainTrade__c.getDescribe().getName();
                        }
                        return MAIN_TRADE_FIELD;
                }
                set;
        }

        public static String PRIORITY_FROM_ORCHARD_FIELD {
                get {
                        if (PRIORITY_FROM_ORCHARD_FIELD == null) {
                        PRIORITY_FROM_ORCHARD_FIELD = WorkOrder.PriorityFromOrchard__c.getDescribe().getName();
                        }
                        return PRIORITY_FROM_ORCHARD_FIELD;
                }
                set;
        }

        public static String EXPENSE_TYPE_CODE_FROM_ORCHARD_FIELD {
                get {
                        if (EXPENSE_TYPE_CODE_FROM_ORCHARD_FIELD == null) {
                        EXPENSE_TYPE_CODE_FROM_ORCHARD_FIELD = WorkOrder.ExpenseTypeCodeFromOrchard__c.getDescribe().getName();
                        }
                        return EXPENSE_TYPE_CODE_FROM_ORCHARD_FIELD;
                }
                set;
        }

        public static String EXPENSE_TYPE_FROM_ORCHARD_FIELD {
                get {
                        if (EXPENSE_TYPE_FROM_ORCHARD_FIELD == null) {
                        EXPENSE_TYPE_FROM_ORCHARD_FIELD = WorkOrder.ExpenseTypeFromOrchard__c.getDescribe().getName();
                        }
                        return EXPENSE_TYPE_FROM_ORCHARD_FIELD;
                }
                set;
        }

        public static String PRIORITY_CODE_FROM_ORCHARD_FIELD {
                get {
                        if (PRIORITY_CODE_FROM_ORCHARD_FIELD == null) {
                        PRIORITY_CODE_FROM_ORCHARD_FIELD = WorkOrder.PriorityCodeFromOrchard__c.getDescribe().getName();
                        }
                        return PRIORITY_CODE_FROM_ORCHARD_FIELD;
                }
                set;
        }

        public static String CONTRACTOR_CODE_FROM_ORCHARD_FIELD {
                get {
                        if (CONTRACTOR_CODE_FROM_ORCHARD_FIELD == null) {
                        CONTRACTOR_CODE_FROM_ORCHARD_FIELD = WorkOrder.ContractorCodeFromOrchard__c.getDescribe().getName();
                        }
                        return CONTRACTOR_CODE_FROM_ORCHARD_FIELD;
                }
                set;
        }

        public static String CONTRACTOR_FIELD {
                get {
                        if (CONTRACTOR_FIELD == null) {
                        CONTRACTOR_FIELD = WorkOrder.Contractor__c.getDescribe().getName();
                        }
                        return CONTRACTOR_FIELD;
                }
                set;
        }

        public static String OVERALL_TARGET_DATE_FROM_ORCHARD_FIELD {
                get {
                        if (OVERALL_TARGET_DATE_FROM_ORCHARD_FIELD == null) {
                        OVERALL_TARGET_DATE_FROM_ORCHARD_FIELD = WorkOrder.OverallTargetDateFromOrchard__c.getDescribe().getName();
                        }
                        return OVERALL_TARGET_DATE_FROM_ORCHARD_FIELD;
                }
                set;
        }

        public static String PROPERTY_NUMBER_FIELD {
                get {
                        if (PROPERTY_NUMBER_FIELD == null) {
                        PROPERTY_NUMBER_FIELD = WorkOrder.PropertyNumber__c.getDescribe().getName();
                        }
                        return PROPERTY_NUMBER_FIELD;
                }
                set;
        }

        public static String REPORTED_BY_FIELD {
                get {
                        if (REPORTED_BY_FIELD == null) {
                        REPORTED_BY_FIELD = WorkOrder.ReportedBy__c.getDescribe().getName();
                        }
                        return REPORTED_BY_FIELD;
                }
                set;
        }

        public static String REPORTED_DATE_FIELD {
                get {
                        if (REPORTED_DATE_FIELD == null) {
                        REPORTED_DATE_FIELD = WorkOrder.ReportedDate__c.getDescribe().getName();
                        }
                        return REPORTED_DATE_FIELD;
                }
                set;
        }

        public static String JOB_UDC_FIELD {
                get {
                        if (JOB_UDC_FIELD == null) {
                        JOB_UDC_FIELD = WorkOrder.JobUDC__c.getDescribe().getName();
                        }
                        return JOB_UDC_FIELD;
                }
                set;
        }
}
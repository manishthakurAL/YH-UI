public with sharing class WorkTypeDecorator {
	public static final String FS_WORKTYPE_DMC = 'DMC';
    public static final String FS_WORKTYPE_ROUTINE = 'Routine';
   
    public static String FIELD_ID {
        get {
            if (FIELD_ID == null) {
                FIELD_ID =  WorkType.Id.getDescribe().getName();
            }
            return FIELD_ID;
        }
        private set;
    }
    
    public static String FIELD_NAME {
        get {
            if (FIELD_NAME == null) {
                FIELD_NAME = WorkType.Name.getDescribe().getName();
            }
            return FIELD_NAME;
        }
        private set;
    }
    
    public static String FIELD_DESCRIPTION {
        get {
            if (FIELD_DESCRIPTION == null) {
                FIELD_DESCRIPTION = WorkType.Description.getDescribe().getName(); 
            }
            return FIELD_DESCRIPTION;
        }
        private set;
    }
    
    public static String FIELD_DESCRIPTION_CUSTOM {
        get {
            if (FIELD_DESCRIPTION_CUSTOM == null) {
                FIELD_DESCRIPTION_CUSTOM = WorkType.Description__c.getDescribe().getName();
            }
            return FIELD_DESCRIPTION_CUSTOM;
        }
        private set;
    }

    public static String FIELD_TERRITORY_GROUP {
        get {
            if (FIELD_TERRITORY_GROUP == null) {
                FIELD_TERRITORY_GROUP = WorkType.TerritoryGroup__c.getDescribe().getName();
            }
            return FIELD_TERRITORY_GROUP;
        }
        private set;
    }
}
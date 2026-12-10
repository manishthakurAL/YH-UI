public class UserDecorator {
    public static final String PROFILE_CUSTOMER_SUCCESS = 'Customer Success';
    public static final String ROLE_CUSTOMER_EXPERIENCE_MANAGER = 'CustomerExperienceManager';
    public static final String ROLE_CUSTOMER_EXPERIENCE_ADVISOR = 'CustomerExperienceAdvisor';
    public static final String ROLE_MONEY_COACH = 'Money Coach';
    public static final String ROLE_PLACE_OFFICER = 'PlaceOfficer';
    public static final String ROLE_PLACE_MANAGER = 'PlaceManager';
    public static final String ROLE_SAFEGUARDING_OFFICER = 'SafeguardingOfficer';
    public static final String PROFILE_SYSTEM_ADMINISTRATOR = 'System Administrator';
    public static final String PROFILE_CUSTOMER_COMMUNITY_PLUS_LOGIN = 'YH Customer Community Plus Login';
    public static final String ROLE_OPERATIVE = 'Operative';
    public static final String PROFILE_FS_SERVICE_RESOURCE = 'FS Service Resource';

    public static Id PROFILE_CUSTOMER_COMMUNITY_PLUS_LOGIN_ID{
        get{
            if(PROFILE_CUSTOMER_COMMUNITY_PLUS_LOGIN_ID == null){
                PROFILE_CUSTOMER_COMMUNITY_PLUS_LOGIN_ID = PROFILE_ID_BY_NAME_MAP.get(PROFILE_CUSTOMER_COMMUNITY_PLUS_LOGIN);
            }
            return PROFILE_CUSTOMER_COMMUNITY_PLUS_LOGIN_ID;
        }
        set;
    }

    public static Id PROFILE_SYSTEM_ADMINISTRATOR_ID{
        get{
            if(PROFILE_SYSTEM_ADMINISTRATOR_ID == null){
                PROFILE_SYSTEM_ADMINISTRATOR_ID = PROFILE_ID_BY_NAME_MAP.get(PROFILE_SYSTEM_ADMINISTRATOR);
            }
            return PROFILE_SYSTEM_ADMINISTRATOR_ID;
        }
        set;
    }

    public static Map<String, Id> PROFILE_ID_BY_NAME_MAP{
        get{
            if(PROFILE_ID_BY_NAME_MAP == null){
                PROFILE_ID_BY_NAME_MAP = new Map<String, Id>();
                for(Profile profileRecord : [SELECT Id, Name FROM Profile]){
                    PROFILE_ID_BY_NAME_MAP.put(profileRecord.Name, profileRecord.Id);
                }
            }
            return PROFILE_ID_BY_NAME_MAP;
        }
        set;
    }
}
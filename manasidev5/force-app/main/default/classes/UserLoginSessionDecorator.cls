public with sharing class UserLoginSessionDecorator {
    public static final String STAGE1_AUTH_FAILED = 'Stage1 - Login - Username/Password Authentication Failed';
    public static final String STAGE1_AUTH_SUCCESS = 'Stage1 - Login - Username/Password Authentication Successful';
    public static final String STAGE1_AUTH_LOCKED = 'Stage1 - Login - Username/Password Authentication Locked';
    public static final String STAGE1_PASSWORD_RESET = 'Stage1 - Password Reset - Username/Password Authentication Not Required'; 

    public static final String STAGE2_PASSWORD_RESET_MFA_PENDNG = 'Stage2 - Password Reset - MFA Authentication Pending';
    public static final String STAGE2_PASSWORD_RESET_MFA_FAILED = 'Stage2 - Password Reset - MFA Authentication Failed';
    public static final String STAGE2_PASSWORD_RESET_MFA_LOCKED = 'Stage2 - Password Reset - MFA Authentication Locked';
    public static final String STAGE2_PASSWORD_RESET_MFA_SUCCESS = 'Stage2 - Password Reset - MFA Authentication Successful';

    public static final String STAGE2_MFA_PENDING = 'Stage2 - Login - MFA Authentication Pending';
    public static final String STAGE2_MFA_LOCKED = 'Stage2 - Login - MFA Authentication Locked';
    public static final String STAGE2_MFA_SUCCESS = 'Stage2 - Login - MFA Authentication Successful';

    public static final String STAGE2_BYPASS_TRUSTED = 'Stage2 - Login - Bypassed due to Trusted Device';

    public static final String JOURNEYTYPE_PASSWORDRESET = 'PasswordReset';
    public static final String PASSWORDRESET_JOURNEYSTATUS = 'CALCULATION-REQUIRED';

    public static final String PASSWORDSET = 'New Password Set';
    public static final String PASSWORDNOTSET = 'New Password Not Set';
    public static final String PASSWORDRESET_INPROGRESS = 'Password Reset In Progress';

    public static final String HEADER_LOGIN_SUCCESS = 'Login Success';
    public static final String HEADER_LOGIN_FAIL = 'Login Fail';
    public static final String HEADER_NO_PORTAL_USER = 'Account Not Registered';
    public static final String HEADER_PASSWORD_RESET_COMPLETED = 'Password Reset Completed';
    public static final String HEADER_PASSWORD_RESET_NOT_COMPLETED = 'Password Reset Not Completed';

    public static final String LOGINSTAGE1OUTCOME_LOGIN_SUCCESS = 'Login Success';
    public static final String LOGINSTAGE1OUTCOME_LOGIN_FAIL = 'Login Fail';
    public static final String LOGINSTAGE1OUTCOME_USERNAMEPASSWORDNOTREQUIRED = 'Username/Password Not Required';
    public static final String LOGINSTAGE2OUTCOME_MFA_SUCCESS = 'MFA Success';
    public static final String LOGINSTAGE2OUTCOME_MFA_FAIL = 'MFA Fail';
    public static final String LOGINSTAGE2OUTCOME_MFA_BYPASS = 'MFA ByPass';

    public static final String PORTAL_ACCOUNT_NOT_REGUSTERED = 'No portal account - not registered';

    public static final String PASSWORDRESETCOMPLETED_TRUSTED = 'Password reset complete - logged in - trusted device';
    public static final String PASSWORDRESETCOMPLETED_NOTTRUSTED = 'Password reset complete - logged in - device not trusted';
    public static final String PASSWORDRESETSTARTED_TRUSTED = 'Password reset started - new password not set , attempted to set trusted device unsuccessful';
    public static final String PASSWORDRESETSTARTED_NOTTRUSTED = 'Password reset initiated - MFA completed - new password not set';

    public static Set<String> LOGIN_SUCCESS_SCENARIOS = new Set<String>{
        'Login successful - trusted device',
        'Login successful - newly trusted device',
        'Login successful - no trusted device'
    };

    public static Set<String> LOGIN_FAIL_SCENARIOS = new Set<String>{
        'Active account - failed login - not locked',
        'Active account - locked out - too many invalid attempts',
        'Login unsuccessful on untrusted device - MFA code failed - account locked',
        'Login unsuccessful on untrusted device - MFA code not completed - account Not locked',
        'MFA code not requested - account Not locked'
    };

    public static Set<String> PASSWORD_RESET_COMPLETED_SCENARIOS = new Set<String>{
        'Password reset complete - logged in - trusted device',
        'Password reset complete - logged in - device not trusted'
    };

    public static Set<String> PASSWORD_RESET_FAILED_SCENARIOS = new Set<String>{
        'Password reset started - MFA code not requested - account Not locked',
        'Password reset started - new password not set , attempted to set trusted device unsuccessful',
        'Password reset initiated - MFA completed - new password not set',
        'Password reset in progress - MFA code unsuccessful and still required - account locked',
        'Password reset in progress - MFA code needed - account Not locked'
    };

    public static Set<String> MERGE_FIELD_SCENARIOS = new Set<String>{
        'Active account - locked out - too many invalid attempts',
        'Password reset in progress - MFA code unsuccessful and still required - account locked',
        'Password reset in progress - MFA code needed - account Not locked',
        'Login unsuccessful on untrusted device - MFA code failed - account locked',
        'Login unsuccessful on untrusted device - MFA code not completed - account Not locked',
        'Password reset started - MFA code not requested - account Not locked'
    };

    public static Map<String, List<String>> FIELD_MAPPING_MERGE_FIELD_SCENARIOS = new Map<String, List<String>>{
        'Active account - locked out - too many invalid attempts' => new List<String>{
            '{{{show minutes left until lockout is complete(u/p)}}}'
        },
        'Password reset in progress - MFA code unsuccessful and still required - account locked' => new List<String>{
            '{{{show minutes left until lockout is complete}}}'
        },
        'Password reset in progress - MFA code needed - account Not locked' => new List<String>{
            '{{{delivery method}}}',
            '{{{number of attempts remaining between 0 and 3}}}',
            '{{{number of resend attempts remaining between 0 and 5}}}',
            '{{{minutes left}}}'
        },
        'Login unsuccessful on untrusted device - MFA code failed - account locked' => new List<String>{
            '{{{show minutes left until lockout is complete}}}'
        },
        'Login unsuccessful on untrusted device - MFA code not completed - account Not locked' => new List<String>{
            '{{{delivery method}}}',
            '{{{number of attempts remaining between 0 and 3}}}',
            '{{{number of resend attempts remaining between 0 and 5}}}',
            '{{{minutes left}}}'
        }
    };

    public static final String SCENARIO1 = 'Active account - failed login - not locked';
    public static final String SCENARIO2 = 'Active account - locked out - too many invalid attempts';
    public static final String SCENARIO3 = 'No portal account - not registered';
    public static final String SCENARIO4 = 'Password reset complete - logged in - trusted device';
    public static final String SCENARIO5 = 'Password reset complete - logged in - device not trusted';
    public static final String SCENARIO6 = 'Password reset started - new password not set , attempted to set trusted device unsuccessful';
    public static final String SCENARIO7 = 'Password reset initiated - MFA completed - new password not set';
    public static final String SCENARIO8 = 'Password reset in progress - MFA code unsuccessful and still required - account locked';
    public static final String SCENARIO9 = 'Password reset in progress - MFA code needed - account Not locked';
    public static final String SCENARIO10 = 'Login successful - trusted device';
    public static final String SCENARIO11 = 'Login successful - newly trusted device';
    public static final String SCENARIO12 = 'Login successful - no trusted device';
    public static final String SCENARIO13 = 'Login unsuccessful on untrusted device - MFA code failed - account locked';
    public static final String SCENARIO14 = 'Login unsuccessful on untrusted device - MFA code not completed - account Not locked';
    public static final String SCENARIO15 = 'Password reset started - MFA code not requested - account Not locked';
    public static final String SCENARIO16 = 'MFA code not requested - account Not locked';

    public static Map<String, Map<String, String>> DETAILROW_RESOLUTIONMAP = new Map<String, Map<String, String>>{
        // Scenario 1: Active account - failed login - not locked
        SCENARIO1 => new Map<String, String>{
            'Next steps' => 'Advise the customer to try logging in again, check email matches CRM and password criteria is met'
        },
        // Scenario 2 & 3: Active account - locked out - too many invalid attempts
        SCENARIO2 => new Map<String, String>{
            'Next steps' => 'Account is locked for 30 mins, advise to retry after lockout has expired. If recurring issue, escalate to expert to unlock',
            'Lock Status' => 'The account will be unlocked in = {{{show minutes left until lockout is complete(u/p)}}}'
        },
        // Scenario 3: No portal account - not registered
        SCENARIO3 => new Map<String, String>{
            'Next steps' => 'Advise active tenant to register or send them the registration link - check that they are a valid customer type ( active/ LCR etc)'
        },
        // Scenario 4: Password reset complete - logged in - trusted device
        SCENARIO4 => new Map<String, String>{
            'Status' => 'Password reset complete - logged in - trusted device'
        },
        // Scenario 5: Password reset complete - logged in - device not trusted
        SCENARIO5 => new Map<String, String>{
            'Status' => 'Password reset complete - logged in - device not trusted'
        },
        // Scenario 6: Password reset started - new password not set , attempted to set trusted device unsuccessful
        SCENARIO6 => new Map<String, String>{
            'Next steps' => 'Advise the customer to set a new password if the password reset screen is still open. If the screen has been closed, ask the customer to restart the password reset process.',
            'Please note' => 'Even though the customer ticked the Trusted Device box, because they did not complete the reset of the password, the Trusted Device request has not been saved, so they will need to select trusted device in their My details section once logged on'
        },
        // Scenario 7: Password reset initiated - MFA completed - new password not set
        SCENARIO7 => new Map<String, String>{
            'Next steps' => 'Advise the customer to set a new password if the password reset screen is still open. If the screen has been closed, ask the customer to restart the password reset process.'
        },
        // Scenario 8: Password reset in progress - MFA code unsuccessful and still required - account locked
        SCENARIO8 => new Map<String, String>{
            'Next steps' => 'Advise the customer to wait for the lockout period to expire. Advise the customer to restart the password reset process and request the MFA code to be sent to mobile ( or email) and enter the code within 10 minutes before it expires. Once MFA is completed they need to set a new password as per the required criteria',
            'Lock Status' => 'The account will be unlocked in = {{{show minutes left until lockout is complete}}}'
        },
        // Scenario 9: Password reset in progress - MFA code needed - account Not locked
        SCENARIO9 => new Map<String, String>{
            'Next steps' => 'Check how many resend codes are available out of the 5 a customer is allowed. Advise the customer to request a new code. Confirm how many submit a code attempts of the 3 available they have remaining. Enter the MFA OTP once received, set a new password and encourage the customer to select Trusted device to remove the need for MFA when logging in.',
            'MFA Specs' => 'Last MFA delivery method = {{{delivery method}}} | MFA code submission attempts remaining = {{{number of attempts remaining between 0 and 3}}} | MFA code resent attempts remaining = {{{number of resend attempts remaining between 0 and 5}}} | The MFA session will end in: {{{minutes left}}}'
        },
        // Scenario 10: Login successful - trusted device
        SCENARIO10  => new Map<String, String>{
            'Status' => 'Login successful - trusted device'
        },
        // Scenario 11: Login successful - newly trusted device
        SCENARIO11 => new Map<String, String>{
            'Status' =>  'Login successful - newly trusted device'
        },
        // Scenario 12: Login successful - no trusted device
        SCENARIO12 => new Map<String, String>{
            'Status' =>  'Login successful - no trusted device'
        },
        // Scenario 13: Login unsuccessful on untrusted device - MFA code failed - account locked
        SCENARIO13 => new Map<String, String>{
            'Next steps' =>  'Advise the customer to:<ol style="margin-top: 4px; margin-bottom: 8px;"><li>Wait for the lockout period to expire.</li><li>Restart the login process.</li><li>Request the MFA code to be sent to their mobile or email.</li><li>Enter the code within 10 minutes before it expires.</li></ol><div style="margin-top: 12px; font-weight: 500; color: #3e3e3e;">💡 Tip: Promote the benefits of a trusted device to avoid future MFA codes for 60 days.</div>',
            'Lock Status' =>  '<div style="font-size: 1.1em; color: #c23934; font-weight: bold; margin-bottom: 4px;">⚠️ Account Locked</div>The account will be unlocked in: <span style="font-size: 1.2em; font-weight: bold; color: #080808;">{{{show minutes left until lockout is complete}}}</span>'
        },
        // Scenario 14: Login unsuccessful on untrusted device - MFA code not completed - account Not locked
        SCENARIO14 => new Map<String, String>{
            'Next steps' => 'Check how many resend codes are available out of the 5 a customer is allowed. Advise the customer to request a new code. Confirm how many submit a code attempts of the 3 available they have remaining. Enter the MFA OTP once received, set a new password and encourage the customer to select Trusted device to remove the need for MFA when logging in.',
            'MFA Specs' => 'Last MFA delivery method = {{{delivery method}}} | MFA code submission attempts remaining = {{{number of attempts remaining between 0 and 3}}} | MFA code resent attempts remaining = {{{number of resend attempts remaining between 0 and 5}}} | The MFA session will end in: {{{minutes left}}}'
        },
        // Scenario 15: Password reset started - MFA code not requested - account Not locked
        SCENARIO15 => new Map<String, String>{
            'Next steps' => 'Advise the customer to start password reset process again. Advise customer MFA code was not requested'
        },
        // Scenario 16: MFA code not requested - account Not locked
        SCENARIO16 => new Map<String, String>{
            'Next steps' => 'Advise customer MFA code was not requested'
        }
    };

    public static string NO_HISTORY_LAST3MONTHS = 'No login history data in last 3 Months';

    public static string LOGIN_MINUTES_LEFT_TO_UNLOCK = '{{{show minutes left until lockout is complete(u/p)}}}';
    public static string MINUTES_LEFT_TO_UNLOCK = '{{{show minutes left until lockout is complete}}}';
    public static string DELIVERY_METHOD = '{{{delivery method}}}';
    public static string MFA_ATTEMPTS_REMAINING = '{{{number of attempts remaining between 0 and 3}}}';
    public static string MFA_RESEND_REMAINING = '{{{number of resend attempts remaining between 0 and 5}}}';
    public static string MINUTES_LEFT = '{{{minutes left}}}';
    public static string ACCOUNT_STATUS = 'Unlocked';

    public static final String IP_ADDRESS = 'IP Address';
}
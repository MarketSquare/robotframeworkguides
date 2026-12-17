*** Settings ***
Resource    waits.resource


*** Variables ***
${ANDROID_ALLOW}    id=com.android.permissioncontroller:id/permission_allow_button
${ANDROID_DENY}     id=com.android.permissioncontroller:id/permission_deny_button


*** Keywords ***
Allow Permission
    IF    '${PLATFORM}' == 'android'
        Tap    ${ANDROID_ALLOW}
    ELSE
        Answer iOS Alert    Allow
    END

Deny Permission
    IF    '${PLATFORM}' == 'android'
        Tap    ${ANDROID_DENY}
    ELSE
        Answer iOS Alert    Don’t Allow
    END

Answer iOS Alert
    [Arguments]    ${button}
    # Click Alert Button doesn't wait for the dialog, so it needs a retry of its own.
    Wait Until Keyword Succeeds    10s    500ms    Click Alert Button    ${button}

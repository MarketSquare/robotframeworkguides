*** Settings ***
Resource    login.resource
Resource    waits.resource


*** Keywords ***
Open PocketNotes
    IF    '${PLATFORM}' == 'android'
        Open Application    ${APPIUM_URL}    platformName=Android    automationName=UiAutomator2
        ...    appPackage=${APP_ID}    settings[disableIdLocatorAutocompletion]=${True}    &{DEVICE}
    ELSE
        Open Application    ${APPIUM_URL}    platformName=iOS    automationName=XCUITest
        ...    bundleId=${APP_ID}    noReset=${True}    &{DEVICE}
    END

Reset App To Note List
    ${landed}    Run Keyword And Return Status    Restart App And Check Note List
    IF    not ${landed}
        Log    Fast reset did not reach the note list; starting a new session.    WARN
        Close Application
        Open PocketNotes
        Log In If Needed
    END

Restart App And Check Note List
    Terminate Application    ${APP_ID}
    Activate Application    ${APP_ID}
    Expect Element    ${NOTE_LIST}    visible    timeout=10s

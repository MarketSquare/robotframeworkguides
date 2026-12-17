*** Settings ***
Resource    waits.resource


*** Keywords ***
Log In As
    [Arguments]    ${username}    ${password}
    Type Into    ${LOGIN_USERNAME}    ${username}
    Type Into    ${LOGIN_PASSWORD}    ${password}
    Tap    ${LOGIN_SUBMIT}
    Wait For Screen    ${NOTE_LIST}

Log In If Needed
    [Documentation]    A new session can clear the app's data, so the app starts on the login
    ...    screen or on the note list. Waits for whichever of the two appears.
    FOR    ${attempt}    IN RANGE    20
        ${logged_in}    Is Visible Now    ${NOTE_LIST}
        IF    ${logged_in}    RETURN
        ${logged_out}    Is Visible Now    ${LOGIN_USERNAME}
        IF    ${logged_out}    BREAK
    END
    Log In As    ${USERNAME}    ${PASSWORD}

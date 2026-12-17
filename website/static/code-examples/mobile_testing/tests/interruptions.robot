*** Settings ***
Resource          common.resource
Suite Setup       Run Keywords    Open PocketNotes    AND    Log In If Needed
Suite Teardown    Close Application
Test Setup        Reset App To Note List


*** Test Cases ***
Unsaved Note Survives A Switch To Another App
    Start Note    Shopping list
    Background Application    5
    Editor Should Contain Title    Shopping list

Unsaved Note Survives Rotation
    Start Note    Shopping list
    Landscape
    Editor Should Contain Title    Shopping list
    Wait For Screen    ${EDITOR_SAVE}
    [Teardown]    Portrait

Saved Note Survives A Restart
    Create Note    Shopping list    Milk, bread, coffee
    Terminate Application    ${APP_ID}
    Activate Application    ${APP_ID}
    Note Should Be In The List    Shopping list


*** Keywords ***
Start Note
    [Arguments]    ${title}
    Tap    ${NOTE_LIST_ADD}
    Type Into    ${EDITOR_TITLE}    ${title}

Editor Should Contain Title
    [Arguments]    ${title}
    Wait For Screen    ${EDITOR_TITLE}
    Element Text Should Be    ${EDITOR_TITLE}    ${title}

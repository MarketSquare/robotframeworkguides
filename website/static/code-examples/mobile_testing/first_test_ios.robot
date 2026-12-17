*** Settings ***
Library             AppiumLibrary    timeout=10s
Test Setup          Open PocketNotes
Test Teardown       Close Application


*** Variables ***
${APPIUM_URL}       http://127.0.0.1:4723
${APP}              ${CURDIR}/apps/PocketNotes.app


*** Test Cases ***
Create A Note
    Wait Until Element Is Visible    accessibility_id=login-username
    Input Text      accessibility_id=login-username    demo
    Input Text      accessibility_id=login-password    demo-password
    Click Element   accessibility_id=login-submit

    Wait Until Element Is Visible    accessibility_id=note-list-add
    Click Element   accessibility_id=note-list-add

    Wait Until Element Is Visible    accessibility_id=editor-title
    Input Text      accessibility_id=editor-title    Shopping list
    Input Text      accessibility_id=editor-body     Milk, bread, coffee
    Click Element   accessibility_id=editor-save

    # The title is also in the editor, so first make sure that the list is open.
    Wait Until Element Is Visible    accessibility_id=note-list
    Wait Until Page Contains    Shopping list


*** Keywords ***
Open PocketNotes
    Open Application    ${APPIUM_URL}
    ...    platformName=iOS
    ...    automationName=XCUITest
    ...    deviceName=iPhone 17
    ...    app=${APP}

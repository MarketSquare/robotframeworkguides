*** Settings ***
Library             AppiumLibrary    timeout=10s
Test Setup          Open PocketNotes
Test Teardown       Close Application


*** Variables ***
${APPIUM_URL}       http://127.0.0.1:4723
${APP}              ${CURDIR}/apps/pocketnotes.apk


*** Test Cases ***
Create A Note
    Wait Until Element Is Visible    id=login-username
    Input Text      id=login-username    demo
    Input Text      id=login-password    demo-password
    Click Element   id=login-submit

    Wait Until Element Is Visible    id=note-list-add
    Click Element   id=note-list-add

    Wait Until Element Is Visible    id=editor-title
    Input Text      id=editor-title    Shopping list
    Input Text      id=editor-body     Milk, bread, coffee
    Click Element   id=editor-save

    # The title is also in the editor, so first make sure that the list is open.
    Wait Until Element Is Visible    id=note-list
    Wait Until Page Contains    Shopping list


*** Keywords ***
Open PocketNotes
    Open Application    ${APPIUM_URL}
    ...    platformName=Android
    ...    automationName=UiAutomator2
    ...    deviceName=Android Emulator
    ...    app=${APP}
    ...    settings[disableIdLocatorAutocompletion]=${True}

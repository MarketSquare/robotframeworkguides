*** Settings ***
Resource    waits.resource


*** Keywords ***
Create Note
    [Arguments]    ${title}    ${body}
    Tap    ${NOTE_LIST_ADD}
    Type Into    ${EDITOR_TITLE}    ${title}
    Type Into    ${EDITOR_BODY}    ${body}
    Tap    ${EDITOR_SAVE}
    Wait For Screen    ${NOTE_LIST}

Search For Note
    [Arguments]    ${text}
    Type Into    ${NOTE_SEARCH}    ${text}

Note Should Be In The List
    [Arguments]    ${title}
    # Note titles are test data, not app texts, so matching on them survives translations.
    Scroll To    xpath=//*[@text="${title}" or @label="${title}"]

Note Should Not Be In The List
    [Arguments]    ${title}
    Wait Until Gone    xpath=//*[@text="${title}" or @label="${title}"]

*** Settings ***
Resource    waits.resource


*** Keywords ***
Long Press
    [Documentation]    Opens the context menu of an element.
    [Arguments]    ${locator}
    Wait For Screen    ${locator}
    ${element}    Get Webelement    ${locator}
    IF    '${PLATFORM}' == 'android'
        # Milliseconds on Android, seconds on iOS.
        Execute Script    mobile: longClickGesture    elementId=${element.id}    duration=${1000}
    ELSE
        Execute Script    mobile: touchAndHold    elementId=${element.id}    duration=${1}
    END

Swipe Row Left
    [Documentation]    Uncovers the actions behind a list row, such as Delete.
    [Arguments]    ${locator}
    Scroll To    ${locator}
    ${row}    Get Webelement    ${locator}
    IF    '${PLATFORM}' == 'android'
        Execute Script    mobile: swipeGesture    elementId=${row.id}    direction=left    percent=${0.75}
    ELSE
        Execute Script    mobile: swipe    elementId=${row.id}    direction=left
    END

Pull To Refresh
    [Documentation]    Swipes down from 30% to 70% of the screen. The list must be at the top.
    ${width}     Get Window Width
    ${height}    Get Window Height
    Swipe    start_x=${width // 2}    start_y=${height * 30 // 100}
    ...    end_x=${width // 2}    end_y=${height * 70 // 100}    duration=500ms

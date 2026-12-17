*** Settings ***
Library     AppiumLibrary    timeout=10s
Library     DateTime


*** Keywords ***
Tap
    [Arguments]    ${locator}
    Wait For Screen    ${locator}
    Click Element    ${locator}

Type Into
    [Arguments]    ${locator}    ${text}
    Wait For Screen    ${locator}
    Clear Text    ${locator}
    Input Text    ${locator}    ${text}

Wait For Screen
    [Documentation]    Waits until the element is visible. Tries again when the screen
    ...    redraws during the wait, but never past the original timeout.
    [Arguments]    ${locator}    ${timeout}=10s
    ${seconds}    Convert Time    ${timeout}
    ${deadline}    Evaluate    time.monotonic() + ${seconds}
    WHILE    True
        ${left}    Evaluate    max(${deadline} - time.monotonic(), 0)
        TRY
            Wait Until Element Is Visible    ${locator}    timeout=${left}
            RETURN
        EXCEPT    *Stale*    type=glob    AS    ${error}
            IF    ${left} == 0    Fail    ${error}
            Log    Screen redrew during the wait, trying again: ${error}
            # Not a wait for the app: limits the retries while the screen keeps redrawing.
            Sleep    200ms
        END
    END

Wait Until Gone
    [Arguments]    ${locator}    ${timeout}=10s
    Wait Until Page Does Not Contain Element    ${locator}    timeout=${timeout}

Is Visible Now
    [Documentation]    Returns whether the element is visible right now. A stale element
    ...    is checked again instead of being reported as not visible.
    [Arguments]    ${locator}
    FOR    ${attempt}    IN RANGE    3
        TRY
            Expect Element    ${locator}    visible    timeout=0.3s    retry_interval=0.1s    loglevel=NONE
            RETURN    ${True}
        EXCEPT    *Stale*    type=glob
            CONTINUE
        EXCEPT    *did not match any elements*    *to be visible*    type=glob
            RETURN    ${False}
        END
    END
    Fail    Element '${locator}' kept going stale.

Scroll To
    [Documentation]    Swipes up until the element is visible, checking after every swipe.
    [Arguments]    ${locator}    ${max_swipes}=10
    FOR    ${swipe}    IN RANGE    ${max_swipes}
        ${visible}    Is Visible Now    ${locator}
        IF    ${visible}    RETURN
        Swipe Up
    END
    ${visible}    Is Visible Now    ${locator}
    IF    not ${visible}    Fail    Element '${locator}' not found after ${max_swipes} swipes.

Swipe Up
    [Documentation]    Swipes from 75% to 35% of the screen height.
    ${width}     Get Window Width
    ${height}    Get Window Height
    Swipe    start_x=${width // 2}    start_y=${height * 75 // 100}
    ...    end_x=${width // 2}    end_y=${height * 35 // 100}    duration=500ms

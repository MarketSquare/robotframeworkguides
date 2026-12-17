*** Settings ***
Library     pabot.PabotLib
Resource    app.resource


*** Keywords ***
Open PocketNotes On A Free Device
    Acquire Value Set
    ${udid}    Get Value From Set    udid
    ${port}    Get Value From Set    system_port
    VAR    &{DEVICE}    udid=${udid}    systemPort=${{int($port)}}    scope=SUITE
    Open PocketNotes

Close PocketNotes And Release The Device
    Close Application
    Release Value Set

*** Settings ***
Library     pabot.PabotLib
Resource    app.resource


*** Keywords ***
Open PocketNotes On A Free Device
    Acquire Value Set
    ${udid}    Get Value From Set    udid
    ${port}    Get Value From Set    port
    IF    '${PLATFORM}' == 'android'
        VAR    &{DEVICE}    udid=${udid}    systemPort=${{int($port)}}    scope=SUITE
    ELSE
        VAR    &{DEVICE}    udid=${udid}    wdaLocalPort=${{int($port)}}
        ...    derivedDataPath=${TEMPDIR}/wda-${udid}    scope=SUITE
    END
    Open PocketNotes

Close PocketNotes And Release The Device
    Close Application
    Release Value Set

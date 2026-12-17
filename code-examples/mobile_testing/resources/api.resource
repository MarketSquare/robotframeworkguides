*** Settings ***
Library     RequestsLibrary


*** Keywords ***
Connect To API
    Create Session    pocketnotes    ${API_URL}    headers=&{API_HEADERS}
    ...    verify=${True}    timeout=10

Create Note Via API
    [Arguments]    ${title}    ${body}=${EMPTY}
    VAR    &{note}    title=${title}    body=${body}
    ${response}    POST On Session    pocketnotes    /notes    json=${note}    expected_status=201
    RETURN    ${response.json()}[id]

Delete All Notes Via API
    DELETE On Session    pocketnotes    /notes    expected_status=204

*** Settings ***
Documentation       First API tests against Restful Booker, a public practice API.
...                 https://restful-booker.herokuapp.com/apidoc/index.html

Library             Collections
Library             RequestsLibrary

Suite Setup         Create Session    booker    https://restful-booker.herokuapp.com    verify=${True}    timeout=10
Suite Teardown      Delete All Sessions


*** Test Cases ***
API Is Up
    ${response}    GET On Session    booker    /ping    expected_status=201
    Should Be Equal    ${response.text}    Created

Create A Booking
    VAR    &{dates}    checkin=2027-03-01    checkout=2027-03-05
    VAR    &{booking}
    ...    firstname=Ada
    ...    lastname=Lovelace
    ...    totalprice=${420}
    ...    depositpaid=${True}
    ...    bookingdates=${dates}
    ...    additionalneeds=Breakfast
    ${response}    POST On Session    booker    /booking    json=${booking}
    VAR    ${created}    ${response.json()}
    Should Be Equal    ${created}[booking][lastname]    Lovelace
    Should Be Equal As Integers    ${created}[booking][totalprice]    420
    Should Be True    ${created}[bookingid] > 0

    ${response}    GET On Session    booker    /booking/${created}[bookingid]
    Should Be Equal As Integers    ${response.status_code}    200
    Dictionary Should Contain Sub Dictionary    ${response.json()}    ${booking}

Unknown Booking Returns 404
    GET On Session    booker    /booking/999999999    expected_status=404

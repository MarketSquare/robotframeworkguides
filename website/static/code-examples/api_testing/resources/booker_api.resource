*** Settings ***
Documentation       Keywords for the Restful Booker API. Tests use these keywords and never
...                 call RequestsLibrary directly, so a change in the API is fixed in one place.

Library             Collections
Library             RequestsLibrary
Library             ../libraries/JsonSchema.py


*** Variables ***
${BOOKER_URL}                   https://restful-booker.herokuapp.com
${BOOKER_USER}                  %{BOOKER_USER=admin}
# The default is the public demo password of Restful Booker. For a real API, leave the
# default out, so a run without the secret fails at once instead of using a wrong one.
${BOOKER_PASSWORD: Secret}      %{BOOKER_PASSWORD=password123}
${SCHEMA_DIR}                   ${CURDIR}/../schemas


*** Keywords ***
Connect To Booker
    [Documentation]    Opens a session without logging in.
    [Arguments]    ${alias}=booker
    VAR    &{headers}    Accept=application/json
    Create Session    ${alias}    ${BOOKER_URL}    headers=${headers}    verify=${True}    timeout=10

Connect To Booker As Admin
    [Documentation]    Opens the session ``booker`` and logs in. Later requests send the token as a cookie.
    Connect To Booker
    # RequestsLibrary logs request and response bodies: keep the password and token out of the log.
    ${level}    Set Log Level    NONE
    VAR    &{credentials}    username=${BOOKER_USER}    password=${BOOKER_PASSWORD.value}
    ${response}    POST On Session    booker    /auth    json=${credentials}
    # The API answers 200 with {"reason": "Bad credentials"} on a wrong password, so check the body.
    Dictionary Should Contain Key    ${response.json()}    token    msg=Login failed: no token in the response
    VAR    &{cookies}    token=${response.json()}[token]
    Update Session    booker    cookies=${cookies}
    [Teardown]    Reset Log Level

Booking Data
    [Documentation]    Returns a valid booking. Override any field with named arguments.
    [Arguments]    &{overrides}
    VAR    &{dates}    checkin=2027-03-01    checkout=2027-03-05
    VAR    &{booking}
    ...    firstname=Ada
    ...    lastname=Lovelace
    ...    totalprice=${420}
    ...    depositpaid=${True}
    ...    bookingdates=${dates}
    ...    additionalneeds=Breakfast
    Set To Dictionary    ${booking}    &{overrides}
    RETURN    ${booking}

Create Booking
    [Documentation]    Creates a booking and returns its id. The test owns this booking.
    [Arguments]    ${booking}
    ${response}    POST On Session    booker    /booking    json=${booking}
    VAR    ${id}    ${response.json()}[bookingid]
    TRY
        Should Be True    isinstance($id, int)
        Validate Json    ${response.json()}[booking]    ${SCHEMA_DIR}/booking.json
    EXCEPT    AS    ${error}
        # The test doesn't have the id yet, so its teardown can't delete this booking.
        Delete Booking    ${id}
        Fail    ${error}
    END
    RETURN    ${id}

Get Booking
    [Arguments]    ${id}
    ${response}    GET On Session    booker    /booking/${id}
    Validate Json    ${response.json()}    ${SCHEMA_DIR}/booking.json
    RETURN    ${response.json()}

Update Booking
    [Arguments]    ${id}    ${booking}
    ${response}    PUT On Session    booker    /booking/${id}    json=${booking}
    RETURN    ${response.json()}

Delete Booking
    [Arguments]    ${id}
    # Restful Booker answers 201 Created on a successful delete.
    DELETE On Session    booker    /booking/${id}    expected_status=201

Booking Should Not Exist
    [Arguments]    ${id}
    GET On Session    booker    /booking/${id}    expected_status=404

Booking Should Be Rejected
    [Documentation]    Sends an invalid booking and expects the API to refuse it.
    [Arguments]    ${booking}
    POST On Session    booker    /booking    json=${booking}    expected_status=400

Change Without Login Should Be Refused
    [Arguments]    ${id}    ${booking}
    Connect To Booker    alias=anonymous
    PUT On Session    anonymous    /booking/${id}    json=${booking}    expected_status=403

Booking Should Have Price
    [Documentation]    Pass the price as a number, such as ``${500}``: the text ``500`` is not equal to it.
    [Arguments]    ${id}    ${price}
    ${booking}    Get Booking    ${id}
    Should Be Equal    ${booking}[totalprice]    ${price}

*** Settings ***
Documentation       Booking tests that create their own data and clean it up afterwards.

Resource            resources/booker_api.resource

Suite Setup         Connect To Booker As Admin
Suite Teardown      Delete All Sessions
Test Setup          Create Test Booking
Test Teardown       Delete Test Booking


*** Test Cases ***
New Booking Can Be Read Back
    [Tags]    smoke
    ${booking}    Get Booking    ${BOOKING_ID}
    Should Be Equal    ${booking}[lastname]    Lovelace
    Should Be Equal    ${booking}[bookingdates][checkin]    2027-03-01

Price Of A Booking Can Be Changed
    ${changed}    Booking Data    totalprice=${500}
    Update Booking    ${BOOKING_ID}    ${changed}
    Booking Should Have Price    ${BOOKING_ID}    ${500}

Deleted Booking Is Gone
    VAR    ${id}    ${BOOKING_ID}
    Delete Booking    ${id}
    VAR    ${BOOKING_ID}    ${None}    scope=TEST
    Booking Should Not Exist    ${id}

Booking Cannot Be Changed Without Login
    ${changed}    Booking Data    totalprice=${1}
    Change Without Login Should Be Refused    ${BOOKING_ID}    ${changed}
    Booking Should Have Price    ${BOOKING_ID}    ${420}

Booking Without Last Name Is Rejected
    [Documentation]    Restful Booker answers 500 instead of 400. Reported, not fixed yet.
    [Tags]    known-issue    robot:skip-on-failure
    ${booking}    Booking Data
    Remove From Dictionary    ${booking}    lastname
    Booking Should Be Rejected    ${booking}


*** Keywords ***
Create Test Booking
    VAR    ${BOOKING_ID}    ${None}    scope=TEST
    ${booking}    Booking Data
    ${id}    Create Booking    ${booking}
    VAR    ${BOOKING_ID}    ${id}    scope=TEST

Delete Test Booking
    IF    $BOOKING_ID is not None    Delete Booking    ${BOOKING_ID}

*** Settings ***
Resource          common.resource
Suite Setup       Run Keywords    Connect To API    AND    Open PocketNotes    AND    Log In If Needed
Suite Teardown    Close Application


*** Test Cases ***
Search Finds A Note By Title
    [Setup]    Run Keywords    Delete All Notes Via API
    ...    AND    Create Note Via API    Shopping list
    ...    AND    Create Note Via API    Trip ideas
    ...    AND    Reset App To Note List
    Search For Note    Trip
    Note Should Be In The List    Trip ideas
    Note Should Not Be In The List    Shopping list

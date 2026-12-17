*** Settings ***
Resource          common.resource
Suite Setup       Run Keywords    Open PocketNotes    AND    Log In If Needed
Suite Teardown    Close Application
Test Setup        Reset App To Note List


*** Test Cases ***
New Note Appears In The List
    Create Note    Shopping list    Milk, bread, coffee
    Note Should Be In The List    Shopping list

*** Settings ***
Library     AppiumLibrary    timeout=10s
Resource    environments/${ENV}.resource
Resource    locators/${PLATFORM}.resource
Resource    app.resource
Resource    api.resource
Resource    login.resource
Resource    notes.resource


*** Variables ***
${ENV}            test
${PLATFORM}       android
${APPIUM_URL}     %{APPIUM_URL=http://127.0.0.1:4723}
&{DEVICE}         deviceName=%{DEVICE_NAME=Android Emulator}

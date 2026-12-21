---
sidebar_label: Appium Library
title: Appium Library
description: Use AppiumLibrary to automate native, hybrid, and mobile-web Android and iOS applications with Robot Framework.
tags: [libraries, mobile]
content_type: how-to
status: current
applicable_versions: "AppiumLibrary 3.2.1 declares support for Python 3.9-3.13; its Appium-Python-Client dependency requires Python 3.10+ from version 6.0 on."
---

## Introduction

Choose [AppiumLibrary](https://github.com/serhatbolsu/robotframework-appiumlibrary) when you need to automate a native, hybrid, or mobile-web app on an Android or iOS device or emulator/simulator. It is an appium testing library for [Robot Framework](https://robotframework.org/). Library can be downloaded from [PyPI](https://pypi.org/project/robotframework-appiumlibrary/).  
It uses Appium to communicate with Android and iOS applications similar to how Selenium WebDriver talks to a web browser.  
AppiumLibrary 3.2.1 declares support for Python 3.9 through 3.13. Its Appium Python Client dependency requires Python 3.10 or newer from version 6.0 on, so use **Python 3.10+** unless you deliberately pin an older client.

:::note[Before you start]
This page assumes Robot Framework is installed. See [Install](/docs/start-here/install). AppiumLibrary also requires a running Appium server and a configured device/emulator — see Device Setup below.
:::

:::tip[Mobile Testing guide]
For setting up Appium, emulators and simulators, finding good locators, and keeping a mobile suite stable and fast, see the [Mobile Testing](/docs/mobile_testing/overview) section.
:::

### Tutorial Videos about RF and Appium

<iframe width="560" height="315" src="https://www.youtube.com/embed/videoseries?list=PL4GZKvvcjS3vAPWLqWbKZogkL5cD71yrT" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen></iframe>

Link to Playlist: https://youtube.com/playlist?list=PL4GZKvvcjS3vAPWLqWbKZogkL5cD71yrT

## Keyword Documentation

See [Keyword Documentation](http://serhatbolsu.github.io/robotframework-appiumlibrary/AppiumLibrary.html) for available keywords and more information about the library in general.

## Installation

Install with pip:

    pip install robotframework-appiumlibrary

## Device Setup

After installing the library, you still need the Appium server, a driver for your platform, and a simulator/emulator or real device to use in tests. iOS and Android have separate paths to follow: see [Environment setup](/docs/mobile_testing/environment_setup) in the Mobile Testing section, or the [Appium driver quickstart](https://appium.io/docs/en/latest/quickstart/uiauto2-driver/).

## Example

:::tip[Appium 2 and 3 serve the WebDriver protocol at `/`]
Appium 1 served it under `/wd/hub`. Appium 2 removed that prefix, so the server URL is `http://127.0.0.1:4723` — pointing `Open Application` at `http://127.0.0.1:4723/wd/hub` makes the session request return 404 against a default Appium 2 or 3 server. If you need the old path for a legacy setup, start the server with `appium --base-path=/wd/hub`.
:::

```robotframework
*** Settings ***
Documentation  Simple example using AppiumLibrary
Library  AppiumLibrary

*** Variables ***
${ANDROID_AUTOMATION_NAME}    UIAutomator2
${ANDROID_APP}                ${CURDIR}/demoapp/ApiDemos-debug.apk
${ANDROID_PLATFORM_NAME}      Android
${ANDROID_PLATFORM_VERSION}   %{ANDROID_PLATFORM_VERSION=11}

*** Test Cases ***
Should send keys to search box and then check the value
  Open Test Application
  Input Search Query  Hello World!
  Submit Search
  Search Query Should Be Matching  Hello World!


*** Keywords ***
Open Test Application
  Open Application  http://127.0.0.1:4723  automationName=${ANDROID_AUTOMATION_NAME}
  ...  platformName=${ANDROID_PLATFORM_NAME}  platformVersion=${ANDROID_PLATFORM_VERSION}
  ...  app=${ANDROID_APP}  appPackage=io.appium.android.apis  appActivity=.app.SearchInvoke

Input Search Query
  [Arguments]  ${query}
  Input Text  txt_query_prefill  ${query}

Submit Search
  Click Element  btn_start_search

Search Query Should Be Matching
  [Arguments]  ${text}
  Wait Until Page Contains Element  android:id/search_src_text
  Element Text Should Be  android:id/search_src_text  ${text}
  ```	

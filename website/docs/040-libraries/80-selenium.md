---
sidebar_label: Selenium Library
title: Selenium Library
description: Install and use SeleniumLibrary, the mature WebDriver-based Robot Framework library for browser test automation.
tags: [libraries, browser-automation]
content_type: how-to
status: current
applicable_versions: version-independent
---

[SeleniumLibrary](https://github.com/robotframework/SeleniumLibrary/) is a web testing library for [Robot Framework](https://robotframework.org) that utilizes the [Selenium](https://www.selenium.dev/) tool internally. It is a mature, widely-adopted choice, especially useful if you need broad browser/driver coverage or already have Selenium-based infrastructure. For projects starting fresh, also consider the newer [Browser Library](/docs/libraries/browser) — see [How to find the right library](/docs/libraries/how-to-choose) for the trade-offs. The project is hosted on [GitHub](https://github.com/robotframework/SeleniumLibrary) and downloads can be found from [PyPI](https://pypi.python.org/pypi/robotframework-seleniumlibrary).

See [Keyword Documentation](https://robotframework.org/SeleniumLibrary/SeleniumLibrary.html) for available keywords and more information about the library in general.

:::note[Before you start]
This page assumes Robot Framework is installed. See [Install](/docs/start-here/install).

You do **not** need to download a WebDriver executable yourself. [Selenium Manager](https://www.selenium.dev/documentation/selenium_manager/) has shipped with Selenium since 4.6 (2022-11-04); it detects your installed browser and fetches a matching driver on the first `Open Browser`. SeleniumLibrary 6.9.0 requires Selenium 4.25 or newer, so any current installation has it.

Only reach for a manually installed ChromeDriver or GeckoDriver if Selenium Manager cannot resolve one — see [driver location troubleshooting](https://www.selenium.dev/documentation/webdriver/troubleshooting/errors/driver_location/).
:::

## Installation instructions

```shell
pip install --upgrade robotframework-seleniumlibrary
```

Afterwards you can import the library into your test case or resource file.


```robotframework	
*** Settings ***
Library    SeleniumLibrary

*** Test Cases ***
Login with correct Username and Password
    Open Browser    url=https://the-internet.herokuapp.com/login    browser=chrome
    Input Text    username    tomsmith
    Input Text    password    SuperSecretPassword!
    Click Button     class:radius
    Element Should Contain    id=flash    You logged into a secure area!
    Click Link    Logout
    Close Browser

Add Tasks And Set To Complete
    Open Browser    url=https://todomvc.com/examples/angular/dist/browser/#    browser=chrome
    Input Text    css:.new-todo    Complete Robot Framework Training
    Press Keys    css:.new-todo    RETURN
    Input Text    css:.new-todo    Write Automated Tests
    Press Keys    css:.new-todo    RETURN
    Input Text    css:.new-todo    Take a nap
    Press Keys    css:.new-todo    RETURN
    Element Text Should Be    class:todo-count    3 items left
    Click Element    xpath: //*[contains(text(), "Complete Robot Framework Training")]/../input
    Element Text Should Be    class:todo-count    2 items left
    Click Element    xpath: //*[contains(text(), "Write Automated Tests")]/../input
    Element Text Should Be    class:todo-count    1 item left
    Click Element    xpath: //*[contains(text(), "Take a nap")]/../input
    Element Text Should Be    class:todo-count    0 items left
```	    

## Where to go next

For the full keyword reference, see the [SeleniumLibrary Keyword Documentation](https://robotframework.org/SeleniumLibrary/SeleniumLibrary.html).

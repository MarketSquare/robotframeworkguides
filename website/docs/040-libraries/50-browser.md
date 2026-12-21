---
sidebar_label: Browser Library
title: Browser Library
description: Set up the Playwright-powered Browser library for fast, reliable Robot Framework web automation, including its Node.js requirement.
tags: [libraries, browser-automation]
content_type: how-to
status: current
applicable_versions: "Requires Python 3.10+ (this page's text below still says 3.7+ and needs updating); the shown Node.js example output is from Node 18, which is now end-of-life — use a current Node.js LTS release."
---

[Robot Framework](https://robotframework.org) Browser library powered by [Playwright](https://playwright.dev/), built for modern web applications where speed, reliability and built-in visibility (traces, videos) matter more than broad legacy-browser support. If you need to support very old browsers or already have a large SeleniumLibrary suite, see [Selenium Library](/docs/libraries/selenium) instead — for guidance on choosing between the two, see [How to find the right library](/docs/libraries/how-to-choose).

Aiming for :rocket: speed, :white_check_mark: reliability and :microscope: visibility.

See [keyword documentation](https://marketsquare.github.io/robotframework-browser/Browser.html) and
[web page](https://robotframework-browser.org/) for more details.

:::note[Before you start]
This page assumes Robot Framework is installed. See [Install](/docs/start-here/install). The Browser library additionally requires Node.js, installed separately (see below).
:::

## Installation instructions

Only Python 3.7 or newer is supported.

1. Install node.js e.g. from https://nodejs.org/en/download/
2. Update pip `pip install -U pip` to ensure latest version is used
3. Install robotframework-browser from the commandline: `pip install robotframework-browser`
4. Install the node dependencies: run `rfbrowser init` in your shell
  - if `rfbrowser` is not found, try `python -m Browser.entry init`

:::caution 
Don't forget to install node.js  
https://nodejs.org/en/download/  
The LTS version is recommended.
:::

You can check your node.js version with `node --version` and your npm version with `npm --version`.

```shell
$ node --version
v18.12.0
$ npm --version
8.19.2
```

`rfbrowser init` installs the Node dependencies and then downloads the Playwright browser binaries — several hundred megabytes, so expect it to take a minute or two. Its output is timestamped log lines and download progress, abridged here:

```shell
$ pip install robotframework-browser

$ rfbrowser init
2026-09-13 16:25:35,991 [INFO    ] ======================================================================
2026-09-13 16:25:35,991 [INFO    ] Installing node dependencies...
2026-09-13 16:25:37,072 [INFO    ] added 73 packages, and audited 74 packages in 917ms
2026-09-13 16:25:37,080 [INFO    ] Installing browser binaries to .../site-packages/Browser/wrapper
2026-09-13 16:25:37,080 [INFO    ] npx --quiet playwright install
2026-09-13 16:25:38,360 [INFO    ] total: 178.7 MiB, progress: 0% 0.0s
2026-09-13 16:26:23,985 [INFO    ] total: 178.7 MiB, progress: 100% 0.0s
2026-09-13 16:27:04,809 [INFO    ] rfbrowser init completed
2026-09-13 16:27:04,809 [INFO    ] ======================================================================
```


## Where to go next

See examples for [ToDo App](/docs/examples/todo), [MFA Login](/docs/examples/mfa_login) and [Vehicle Insurance](/docs/examples/insurance).
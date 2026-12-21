---
sidebar_label: Choosing a library
title: Choosing a library for mobile testing
description: Compare the Robot Framework libraries for testing Android and iOS apps, and pick one that fits your team.
tags: [mobile, libraries]
content_type: explanation
status: current
applicable_versions: "written in December 2026 for Python 3.10+, Robot Framework 7.0+ and AppiumLibrary 3.2.1"
---

Robot Framework needs a library to drive a mobile app. This page compares the options, so you
can pick one that fits your team, and explains what each choice means for how you write tests.

:::caution[Check the versions]
The findings on this page were **checked in December 2026** against the versions named in each
section. Mobile tooling moves fast, and the younger libraries here change from month to month.
Check the release notes before you decide.
:::

## The options

| | AppiumLibrary | Your own library on Appium | Your own library on Mobilewright | Mobilewright's own test runner |
| --- | --- | --- | --- | --- |
| **What it is** | Ready-made Robot Framework library | Keywords you write on top of the Appium Python client | Keywords you write on top of Mobilewright or `mobilecli` | TypeScript framework in the style of Playwright |
| **Version checked** | 3.2.1 | Appium Python client 6.7.0 | Mobilewright 1.1.0 | 1.1.0 |
| **Writes tests in** | Robot Framework | Robot Framework | Robot Framework | TypeScript or JavaScript |
| **Talks to the device through** | Appium server and its drivers | Appium server and its drivers | `mobilecli` | `mobilecli` |
| **Android and iOS** | Yes | Yes | Yes | Yes |

The first decision is whether you want to stay with Robot Framework. If your team already has
Robot Framework suites, keywords and reports, a Robot Framework library lets you reuse all of
that. Mobilewright's own runner gives up that reuse in exchange for a different programming
model, described below.

## AppiumLibrary

[AppiumLibrary](/docs/libraries/appium) is the established choice: it has been
around for years, has a large user base, and runs on [Appium](https://appium.io), which is the
most widely used mobile automation server. Anything Appium can do, such as real devices,
device clouds, hybrid apps with web views, or platform-specific commands, you can reach from
AppiumLibrary.

Checked in version **3.2.1** (released December 2025):

- **Actions don't wait.** `Click Element`, `Input Text` and similar keywords look the element
  up once and fail straight away if it isn't there. You add an explicit wait first, such as
  `Wait Until Element Is Visible`.
- **Waits fail on a stale element.** The `Wait Until ...` keywords retry until the element is
  found, but if the app redraws the element while the wait checks it, the wait stops with a
  stale element error instead of trying again. This is the most common cause of flaky mobile
  tests; [Stable tests](/docs/mobile_testing/stable_tests) shows how to handle it.
- **Retrying assertions exist.** `Expect Element` checks a state (visible, not visible, enabled,
  disabled) and retries on any error until a timeout, stale elements included. `Expect Text` does the
  same for a text, but only for visible and not visible.
- **Element handles are possible.** `Get Webelements` returns live element objects. They go
  stale when the screen redraws, so storing them in variables is a common source of failures.
- **`Input Text` sends keys to the field.** Whether existing text is replaced or kept depends
  on the platform and driver; use `Clear Text` first when it matters.

Choose AppiumLibrary when you need the broadest platform coverage, real devices or device
clouds, or when your team already knows Appium. Plan to write a small set of your own wait
keywords on top of it, as the [Stable tests](/docs/mobile_testing/stable_tests) page describes.

## Mobilewright

[Mobilewright](https://mobilewright.dev) is a newer framework, inspired by Playwright. It
doesn't use Appium: it controls devices through its own tool,
[mobilecli](https://github.com/mobile-next/mobilecli).

Checked in version **1.1.0** (released December 2026, a week after 1.0.0):

- **Locators wait automatically** and assertions retry, as in Playwright.
- **No element handles.** Locators are looked up again on every action, so the stale element
  errors described above can't happen in the same way.
- Written in TypeScript, for **Node.js 22.12 or newer**. There is no official Python package.
- Young but very active: hundreds of commits and frequent releases in 2026.

### Using Mobilewright's own test runner

Mobilewright comes with its own test runner, based on Playwright Test, with fixtures, retries
and HTML reports. Tests are written in **TypeScript or JavaScript**. Choose it when your team is
comfortable with TypeScript, is starting fresh, and doesn't need to reuse Robot Framework
keywords and reports.

### Using Mobilewright from Robot Framework

To keep your tests in Robot Framework, write a small library of your own that drives
Mobilewright, in the same way as [your own library on Appium](#writing-your-own-library). You
decide which keywords exist and how they wait, and you aren't tied to the release pace of a
third-party wrapper. There are two routes:

- **From Python, through `mobilecli`.** `mobilecli server start` starts a server with a
  [JSON-RPC API](https://github.com/mobile-next/mobile-openrpc/blob/main/mobilecli/openrpc.md)
  over HTTP and WebSocket: list devices, launch apps, read the screen's element tree, tap, type
  and swipe. A Python library calls it with plain HTTP requests. This route is low-level, much
  like the Appium client: you get the element tree and coordinates, and you write the waiting
  and locator matching yourself.
- **From Node.js, through the Mobilewright library.** Write the keywords in TypeScript with the
  `mobilewright` package, which gives you its auto-waiting locators, and make them available
  to Robot Framework through the
  [remote library interface](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html#remote-library-interface).
  Your tests import them with `Library    Remote    http://127.0.0.1:8270`. You keep
  Mobilewright's waiting, at the cost of running and maintaining a small Node.js service.

:::note[Check the licence]
`mobilecli` is released under the FSL-1.1-Apache-2.0 licence, which has some restrictions for
the first two years after each release, while Mobilewright itself is Apache 2.0. Check that
the licence works for your organisation before you build on it.
:::

There is also a community Robot Framework library,
[robotframework-mobilewright](https://github.com/MarketSquare/robotframework-mobilewright),
built on the `mobilecli` route. It shows how such a library can look, and you can borrow from
it. In its only release so far, **0.1.0** (May 2026), actions don't wait, `Fill Element`
doesn't clear existing text, and the automatic waiting added to its main branch afterwards
hadn't been released by December 2026.

## Writing your own library

Whichever tool drives the device, a library of your own gives you full control over how
waits, retries and element lookups work. Robot Framework makes this easy: a
[Python library](/docs/extending/custom-libraries/python_library) is a class
or module whose methods become keywords.

- **On Appium**, write it on top of the [Appium Python client](https://github.com/appium/python-client).
  Teams usually do this for a handful of keywords next to AppiumLibrary, not instead of it.
  For example, a wait that tries again when the element goes stale is a few lines of Python;
  [Stable tests](/docs/mobile_testing/stable_tests) shows one.
- **On Mobilewright**, use one of the two routes above.

Keep the library small and close to your app's needs: a few well-tested keywords for finding,
waiting, tapping, typing and scrolling are enough to build everything else in Robot Framework
resource files.

## How to compare them yourself

If you are choosing for a real project, try the candidates on **your own app**, with a few of
your real test flows. Compare them on:

| Criterion | What to check |
| --- | --- |
| **Waiting** | Do actions wait for the element, or do you add explicit waits? Do waits survive the screen redrawing? |
| **Element handling** | Can tests hold stale element objects, or is every lookup fresh? |
| **Typing and scrolling** | Does typing replace or append? Does scrolling into view work on both platforms? |
| **Platform coverage** | Android and iOS, emulators and real devices, device clouds, hybrid apps. |
| **Maturity** | Release history, number of users, open issues, how quickly bugs get fixed. |
| **Robot Framework fit** | Keyword documentation, logs and screenshots on failure, editor support. |
| **Your team** | Which languages and tools does your team already know? |

Measure flakiness and speed over **several runs** of the same tests, not one. A single run
says little about a flaky suite; [Speed and measuring](/docs/mobile_testing/speed_and_measuring) explains how to
measure it properly.

:::tip
A library with fewer built-in waits isn't automatically worse. Most of the flakiness
differences between libraries can be closed with a few well-written keywords. Compare what
the suite looks like **after** you fix the obvious problems, not before.
:::

---
sidebar_label: Speed and measuring
title: Speed and measuring
description: Find out where the time goes in a mobile test run, make it faster and measure the result.
tags: [mobile, execution]
content_type: how-to
status: current
applicable_versions: "written in December 2026 for Python 3.10+, Robot Framework 7.0+ and AppiumLibrary 3.2.1"
---

Every step in a mobile test travels from Robot Framework through the Appium server and a driver to
the device, and then waits for an app that is drawing its screen. This page shows where that
time goes on Android and iOS, how to recognise each cause in your own results, and what you can do
about it.

## Where the time goes

| Cause | What you see in the log | Platform |
| --- | --- | --- |
| [Starting a session](#starting-a-session) | `Open Application` takes long, above all in the first suite on a machine | Both, iOS most |
| [An app that never becomes idle](#an-app-that-never-becomes-idle) | **Every** keyword on one screen is slow, also with a good locator | Both |
| [Animations](#animations) | Each tap takes a second or two longer than you'd expect | iOS |
| [Finding elements](#finding-elements) | Keywords with XPath are slow, and slower on screens with a lot of content | Both, iOS most |
| [Checks that answer "no"](#checks-that-answer-no) | Many failed keywords and screenshots in tests that pass | Both |
| [Resetting the app](#resetting-the-app) | The setup takes as long as the test itself | Both |

## Find out which one you have

Robot Framework records the duration of every keyword in `output.xml`. Two tools turn that into
something you can read, and each has its own page in these guides:

- [Robot Framework Metrics](/docs/reporting/robot_framework_metrics) makes a report of
  **one run**. Its keyword table shows how often each keyword ran, how often it failed and how long
  it took. Use it to find slow keywords.
- [Robot Framework Dashboard](/docs/reporting/robot_framework_dashboard) collects
  **many runs**. Use it to see whether the suite gets slower with a new version of the app, and to
  find flaky tests.

For a mobile suite, read the numbers like this:

- **Look at library keywords** such as `Open Application`, `Click Element` and `Wait Until Element Is
  Visible`. Your own keywords include the time of everything they call.
- **Compare screens, not only keywords.** If `Click Element` is fast on average but slow on one
  screen, the cause is that screen. Open `log.html` and compare the same keyword on two screens.
- **Keep platforms and kinds of devices apart.** Android and iOS are slow for different reasons, and
  an emulator on a busy CI machine says little about a real phone. An average over all of them
  describes none of them. In the Dashboard, give each run tags and filter on them:

  ```bash
  robotdashboard -o results/android/output.xml:android:emulator -d results/dashboard.db
  robotdashboard -o results/ios/output.xml:ios:simulator -d results/dashboard.db
  ```

- **Ask the Appium server where the time went.** Start it with
  `appium --log-level debug --log-timestamp`. The log shows
  when a command was passed on to the device (`Proxying ...`) and when the answer came back. A long
  gap there means that the device or the app is slow, not your test.

## Starting a session

`Open Application` installs the app if needed, starts the driver's helper app on the device, and
launches your app. Three things make it cheaper:

**Start fewer sessions.** Open the app once per suite, and restart it between tests within the same
session. See [Bringing the app to a known state](/docs/mobile_testing/suite_design#bringing-the-app-to-a-known-state).

**Install the app once.** With `appium:app`, the driver installs the app again when the build changed
(Android), or by default in every session (iOS). When many suites test the same build, [install it beforehand](/docs/mobile_testing/environment_setup#installing-the-build)
and start it by its ID.

**Don't build WebDriverAgent on every machine (iOS).** On a machine that hasn't run iOS tests before,
the first session builds WebDriverAgent with Xcode, which takes minutes. A CI machine that starts
clean pays for that in every run. For simulators with iOS 17 or newer, download a ready-made build
once:

```bash
appium driver run xcuitest download-wda -- --outdir=/path/to/wda --kind=sim --platform=ios
```

Then tell the driver to use it:

```robot
Open Application    ${APPIUM_URL}    platformName=iOS    automationName=XCUITest
...    usePreinstalledWDA=${True}
...    prebuiltWDAPath=/path/to/wda/WebDriverAgentRunner-Runner.app
...    &{DEVICE}    bundleId=${APP_ID}
```

Download it again after you update the driver, because the two versions belong together. Remove the old
folder first: the command stops if `--outdir` already exists. Real devices
also need the build to be signed; see
[Run Prebuilt WDA](https://appium.github.io/appium-xcuitest-driver/latest/guides/run-prebuilt-wda/).

## An app that never becomes idle

Before the driver looks for or uses an element, it waits until the app has finished drawing. That makes tests
more stable: a tap doesn't land on a button that is still moving. But some screens never finish. A
spinner, a carousel that moves by itself or a looping video keeps the app busy, and the driver then
waits for its maximum: **10 seconds** by default on both platforms.

One keyword can wait for that maximum several times. On an Android emulator with an animation that never
ended, one `Click Element` took 40 seconds: 10 to find the element, and 30 to tap it.

You recognise it by a screen where everything is slow, while the same keywords are fast on the next
screen. No locator fixes that. In order of preference:

1. **Ask the developers** to switch off endless animations in the
   [test build](/docs/mobile_testing/environment_setup#ask-for-a-test-build). This solves the cause.
2. **Lower the maximum** with the `waitForIdleTimeout` setting. Mind the unit: Android counts in
   **milliseconds**, iOS in **seconds**.

```robot
# Android: wait at most 1 second
Open Application    ${APPIUM_URL}    platformName=Android    automationName=UiAutomator2
...    appPackage=${APP_ID}    settings[waitForIdleTimeout]=${1000}    &{DEVICE}

# iOS: wait at most 1 second
Open Application    ${APPIUM_URL}    platformName=iOS    automationName=XCUITest
...    bundleId=${APP_ID}    settings[waitForIdleTimeout]=${1}    &{DEVICE}
```

:::caution[Don't set it to 0]
With `0` the driver doesn't wait at all. Taps can then land on an element that is still moving, and
you trade a slow suite for a flaky one. Lower the value step by step, and check over several runs
that the suite stays stable.
:::

## Animations

**iOS:** after each action that changes the screen, such as a tap, the driver waits until the
animations are done, for at most 2 seconds. In a suite with hundreds of taps that adds up. On
simulators, `reduceMotion=${True}` in `Open Application` turns on the iOS setting that limits
animations. The maximum itself is the `animationCoolOffTimeout` setting, in seconds.

**Android:** the UiAutomator2 driver already switches off the system's window animations during a
session. Animations that the app draws itself can still run; ask for a test build without them.

## Finding elements

The way you look for an element decides how much work the device has to do:

- **A test ID** (`id`, `accessibility_id`) or a native iOS query uses the platform's own search.
- **XPath** isn't something the platforms know. The driver first has to make a copy of the whole
  element tree, with all attributes, and then searches in that copy. On iOS this is especially
  expensive, and it gets worse with every element on the screen.

So the same XPath can be fine on a login screen and slow on a list with images, buttons and labels in
each row. If the slow keywords in your report use XPath, replace those locators first, starting with
the screens that have the most content. See
[Locators and Appium Inspector](/docs/mobile_testing/locators_and_inspector#locator-strategies) for the alternatives,
and ask the developers for a test ID where there is none.

A wait repeats the search until the element appears. A slow locator in a wait is therefore slow
several times in a row.

## Checks that answer "no"

Mobile tests often need to ask whether something is on the screen: is the list item visible yet, is
the user logged in, did a "what's new" dialog appear? When the answer is "no", AppiumLibrary treats
it as a failed keyword, even when your test catches the failure. For each failure it takes a
**screenshot**, which has to travel from the device to your computer. A scroll loop
takes one for every swipe, and nobody looks at them.

Switch that off around the check, and turn it on again afterwards:

```robot
Is Visible Without Screenshot
    [Arguments]    ${locator}
    ${previous}    Register Keyword To Run On Failure    Nothing
    TRY
        ${visible}    Is Visible Now    ${locator}
    FINALLY
        Register Keyword To Run On Failure    ${previous}
    END
    RETURN    ${visible}
```

`Is Visible Now` comes from [Stable tests](/docs/mobile_testing/stable_tests#pattern-3-turning-a-stale-element-into-a-wrong-answer).

Also look at checks that **never** say "yes". A dialog that was removed from the app, or a test ID
that is missing in this build, costs time in every test, and nothing turns red.

## Resetting the app

Restarting the app takes a few seconds; a new session takes much longer. The reset keyword in
[Suite design](/docs/mobile_testing/suite_design#bringing-the-app-to-a-known-state) restarts the app first, and starts
a new session only if that didn't work. It logs a warning when that happens. **Count those warnings**:
if the start screen is still animating when the check runs, every test can end up on the slow route
while all tests pass.

Logging in through the UI is the other large cost. Keep the login between tests by restarting the app
instead of clearing its data, and test the login screen itself in its own suite.

## Measuring flakiness on devices

A test is flaky when it passes and fails on the **same build**. On mobile, add: on the **same kind of
device, with the same OS version**. A test that always passes on one phone and always fails on another
isn't flaky. It found a difference between devices, such as a button that falls off a smaller
screen, and waiting longer won't help.

So run the suite several times on one device before you draw conclusions, and tag the runs with the
device:

```bash
for run in 1 2 3 4 5; do
    robot --pythonpath resources --output results/pixel8-$run/output.xml -v PLATFORM:android tests/
    robotdashboard -o results/pixel8-$run/output.xml:android:pixel8 -d results/dashboard.db
done
```

| Result | What it usually means |
| --- | --- |
| Passes and fails on one device | Flaky: look for the pattern in [Stable tests](/docs/mobile_testing/stable_tests) |
| Fails on one device, passes on others | A difference in screen size, OS version or manufacturer. Check the app first, then the locator and scrolling |
| Fails on iOS, passes on Android, or the other way round | A platform difference in the app, the locator file or the driver |
| Many tests fail from one moment on | The device or emulator is in trouble: out of memory, disconnected, or a system dialog covers the app. Look at the first screenshot |

## What to do first

Change one thing at a time and measure again on the same device. This order usually gives the most
for the least work:

| Change | Who |
| --- | --- |
| Replace a new session per test by restarting the app | Test team |
| Stop building WebDriverAgent in every CI run | Test team |
| Replace XPath on busy screens by test IDs | Test team and developers |
| Switch off endless animations in the test build | Developers |
| Skip screenshots for checks that may answer "no" | Test team |
| Lower `waitForIdleTimeout`, if the app can't be changed | Test team, with care for stability |

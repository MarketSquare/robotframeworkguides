---
sidebar_label: Gestures, keyboard and dialogs
title: Gestures, keyboard and system dialogs
sidebar_position: 6
---

A phone is more than a small browser window. Users swipe and long-press, the keyboard covers half
the screen, the system puts its own dialogs on top of your app, and a call or a lost connection can
interrupt everything. This page shows how to handle these in a test, and how to test that your app
handles them well.

The examples use the keywords `Tap`, `Type Into`, `Wait For Screen` and `Scroll To` from
[Stable tests](stable_tests.md#putting-it-together-one-place-for-waits-and-taps). Locators such as
`${EDITOR_TITLE}` come from the [locator file per platform](locators_and_inspector.mdx#one-test-two-platforms).

## Scrolling and elements outside the screen

Many failures around scrolling come from mixing up three different things:

| Question | What answers it |
| --- | --- |
| Is the element **in the element tree**? | `Wait Until Page Contains Element`, `Get Matching Xpath Count` |
| Is it **visible**? | `Wait Until Element Is Visible`, `Expect Element ... visible` |
| Can it be **tapped** right now? | Nothing, directly: it must be on screen, inside the visible part of its list, and not covered by a toolbar, the keyboard or a dialog |

A test that waits for the first and then taps is relying on luck. Wait for the second, and make
sure of the third before you tap.

### What exists before you scroll

Whether an element outside the screen exists at all depends on the kind of view, not on your
test:

- **Plain scroll views** (a settings screen, a long form) create all their content up front.
  Elements below the screen exist, but aren't visible.
- **Recycling lists** (Android `RecyclerView`, iOS table and collection views, React Native
  `FlatList`, Flutter `ListView.builder`) only create the rows around the visible part, and
  reuse them while scrolling. A row three screens down **doesn't exist** until you scroll near
  it. No wait, timeout or setting changes that.

The platforms also differ in what they show you:

- **Android** (UiAutomator2) leaves invisible elements out of the page source and XPath
  results by default. You can include them with the
  [`allowInvisibleElements`](https://appium.github.io/appium-uiautomator2-driver/latest/reference/settings/#allowinvisibleelements)
  setting, for example with `settings[allowInvisibleElements]=${True}` in `Open Application`.
  That makes hidden elements findable, which can help to check that something exists; it
  doesn't make rows that a list hasn't created appear, it doesn't make anything tappable, and
  it makes the page source larger and lookups slower.
- **iOS** (XCUITest) often includes elements outside the screen in the tree, so a presence wait
  can succeed while the element is still out of reach. Its `visible` attribute comes from the
  accessibility layer and, as the driver documentation warns, isn't always reliable. The
  `hittable` attribute, which comes from XCTest itself, is the better question before a tap:
  `Get Element Attribute    ${locator}    hittable` returns `true` when XCTest can tap the
  element. Ask it about the button itself: for an element that isn't exposed to
  accessibility, often a container around other elements, it is always `false`.

### Scrolling with the driver's own commands

Both drivers have scroll commands that you call with `Execute Script`. They run on the device,
so they need fewer round trips than a swipe-and-check loop in Robot Framework.

**Android** (UiAutomator2 driver 10.3 or newer): `mobile: scroll` scrolls until an element is
visible, and stops at the end of the content or after `maxSwipes` swipes:

```robot
Scroll To Note On Android
    [Arguments]    ${note_id}
    Execute Script    mobile: scroll
    ...    strategy=id    selector=${note_id}    maxSwipes=${20}
```

With test IDs from React Native or Flutter, this only works when the driver doesn't add the app's
package to the ID. See [Bare resource IDs on Android](locators_and_inspector.mdx#bare-resource-ids-on-android).

`mobile: scrollGesture` does one scroll and returns whether there is more content, which gives
you a reliable end-of-list check instead of a guessed number of swipes:

```robot
Scroll List To The End
    [Arguments]    ${list_locator}
    ${list}    Get Webelement    ${list_locator}
    WHILE    True    limit=50
        ${more}    Execute Script    mobile: scrollGesture
        ...    elementId=${list.id}    direction=down    percent=${0.8}
        IF    not ${more}    BREAK
    END
```

:::caution[`UiScrollable` and `UiSelector` are on their way out]
Older examples scroll with `android=new UiScrollable(...).scrollIntoView(...)` locators. Google
is removing `UiScrollable` and `UiSelector` from UI Automator, and the UiAutomator2 driver
already warns when it sees them. Its
[migration guide](https://appium.github.io/appium-uiautomator2-driver/latest/guides/migrating-from-uiscrollable/)
lists the replacements, `mobile: scroll` and `mobile: scrollGesture` among them.
:::

**iOS** (XCUITest driver): `mobile: scroll` scrolls a container until a child matching a
predicate is reached, or one page in a direction:

```robot
Scroll To Note On iOS
    [Arguments]    ${note_id}
    ${list}    Get Webelement    ${NOTE_LIST}
    Execute Script    mobile: scroll
    ...    elementId=${list.id}    predicateString=name == "${note_id}"
```

The driver documentation notes that this command relies on undocumented XCTest behaviour and
can fail when the target is many pages away. For long lists, a loop like `Scroll To` from
[Stable tests](stable_tests.md#pattern-5-swipe-and-sleep-instead-of-waiting) is more predictable.

The `Get Webelement` calls above hold a reference to the list itself, not to its rows. The rows
change while scrolling; the list normally stays. If the list does go stale in your app, look it
up again inside the loop, as [Stable tests](stable_tests.md#pattern-2-holding-element-handles-across-a-redraw)
recommends.

### More things that trip up scrolling

- **Scroll the right view.** A screen can have several scrollable areas: a horizontal carousel
  inside a vertical list, for example. Swiping in the middle of the screen scrolls whichever is
  there. Scroll a specific container (by its test ID) instead of the screen.
- **Horizontal lists** need horizontal swipes (`direction=left` or `right`), and usually a
  container to scroll, because a horizontal swipe across the whole screen may switch tabs or go
  back instead.
- **Don't swipe from the screen edges.** Swipes that start at the very top, bottom or sides
  open the notification shade, go back, or switch apps. Start swipes well inside the screen,
  as the `Swipe Up` keyword in [Stable tests](stable_tests.md#pattern-5-swipe-and-sleep-instead-of-waiting)
  does (75% to 35% of the height).
- **Scroll back up when needed.** After a test scrolled down, the next action may need an
  element near the top. Reset the app (see [Suite design](suite_design.mdx#bringing-the-app-to-a-known-state))
  or scroll up explicitly; don't assume where the list is.

## Other gestures

A gesture often has no visible button, so ask the developers or the designer which gestures a screen
supports. AppiumLibrary has keywords for some of them (`Swipe`, `Drag And Drop`, `Tap` with a `count`). For the
rest, both drivers have commands that work on an **element** instead of on coordinates, so they
don't depend on the size of the screen. Their names and units differ per platform, which makes them a
good candidate for keywords of your own:

```robot title="resources/gestures.resource"
*** Settings ***
Resource    waits.resource


*** Keywords ***
Long Press
    [Documentation]    Opens the context menu of an element.
    [Arguments]    ${locator}
    Wait For Screen    ${locator}
    ${element}    Get Webelement    ${locator}
    IF    '${PLATFORM}' == 'android'
        # Milliseconds on Android, seconds on iOS.
        Execute Script    mobile: longClickGesture    elementId=${element.id}    duration=${1000}
    ELSE
        Execute Script    mobile: touchAndHold    elementId=${element.id}    duration=${1}
    END

Swipe Row Left
    [Documentation]    Uncovers the actions behind a list row, such as Delete.
    [Arguments]    ${locator}
    Scroll To    ${locator}
    ${row}    Get Webelement    ${locator}
    IF    '${PLATFORM}' == 'android'
        Execute Script    mobile: swipeGesture    elementId=${row.id}    direction=left    percent=${0.75}
    ELSE
        Execute Script    mobile: swipe    elementId=${row.id}    direction=left
    END

Pull To Refresh
    [Documentation]    Swipes down from 30% to 70% of the screen. The list must be at the top.
    ${width}     Get Window Width
    ${height}    Get Window Height
    Swipe    start_x=${width // 2}    start_y=${height * 30 // 100}
    ...    end_x=${width // 2}    end_y=${height * 70 // 100}    duration=500ms
```

Pinching and double-tapping work the same way. See the gesture commands of the
[UiAutomator2 driver](https://appium.github.io/appium-uiautomator2-driver/latest/reference/execute-methods/)
and the [XCUITest driver](https://appium.github.io/appium-xcuitest-driver/latest/reference/execute-methods/).

**Always check the result of a gesture.** Appium reports that the finger moved, not that the app
did something with it. A swipe that was too short simply springs back, and the command still
succeeds. After `Swipe Row Left`, wait for the Delete button before you go on.

## The keyboard covers the screen

After typing into a field, the next field or button may be under the on-screen keyboard.
`Is Keyboard Shown` tells you whether it is open. How to close it differs per platform:

- **Android:** `Hide Keyboard` closes it.
- **iOS:** iPhone keyboards often have no key to close them, and then `Hide Keyboard` **fails**. Do
  what a user would do: tap an empty part of the screen, swipe down, or press the key that
  submits the form. iPad keyboards usually do have such a key.

```robot
Close Keyboard
    [Documentation]    On iOS, taps an element that does nothing itself, such as the screen title.
    [Arguments]    ${neutral_element}
    ${shown}    Is Keyboard Shown
    IF    not ${shown}    RETURN
    IF    '${PLATFORM}' == 'android'
        Hide Keyboard
    ELSE
        Click Element    ${neutral_element}
    END
```

Tapping next to the field only closes the keyboard if the app was built that way. If it wasn't, and
there is no other way to close it, you have found a problem for your users too: they can't reach the
button either. Don't work around that in the test. Report it.

## System dialogs and permissions

"Allow PocketNotes to send you notifications?" looks like part of the app, but the **operating system**
shows it. It covers the app, so the next step of your test fails because an element is "missing".
The screenshot in the log shows the real cause.

Such a failure often looks random, because the system remembers the answer. The dialog appears
after a fresh install or when the app's data was cleared, and stays away in the next run. A test that
passes on your own phone, where you tapped **Allow** weeks ago, then fails on a clean emulator in CI.

### When the dialog isn't what you're testing

Give the permission beforehand, so the dialog never appears:

```robot
# Android: grants the permissions that the app asks for
Open Application    ${APPIUM_URL}    platformName=Android    automationName=UiAutomator2
...    appPackage=${APP_ID}    autoGrantPermissions=${True}    &{DEVICE}

# iOS, simulators only: set each permission
Open Application    ${APPIUM_URL}    platformName=iOS    automationName=XCUITest
...    bundleId=${APP_ID}    noReset=${True}    &{DEVICE}
...    permissions={"${APP_ID}": {"photos": "yes"}}
```

For some permissions, the iOS driver needs the tool
[applesimutils](https://github.com/wix/AppleSimulatorUtils) on the Mac.

For iOS there is also `autoAcceptAlerts=${True}`, which works on real devices too. Be careful with it:
it accepts **every** alert, including one that your test should have noticed, such as "Delete this
note?".

### When you are testing the dialog

Answer it like a user would:

```robot title="resources/dialogs.resource"
*** Settings ***
Resource    waits.resource


*** Variables ***
${ANDROID_ALLOW}    id=com.android.permissioncontroller:id/permission_allow_button
${ANDROID_DENY}     id=com.android.permissioncontroller:id/permission_deny_button


*** Keywords ***
Allow Permission
    IF    '${PLATFORM}' == 'android'
        Tap    ${ANDROID_ALLOW}
    ELSE
        Answer iOS Alert    Allow
    END

Deny Permission
    IF    '${PLATFORM}' == 'android'
        Tap    ${ANDROID_DENY}
    ELSE
        Answer iOS Alert    Don’t Allow
    END

Answer iOS Alert
    [Arguments]    ${button}
    # Click Alert Button doesn't wait for the dialog, so it needs a retry of its own.
    Wait Until Keyword Succeeds    10s    500ms    Click Alert Button    ${button}
```

Things to know per platform:

- **Android** shows the dialog as a screen of another app, so you can find its buttons with the
  [Inspector](locators_and_inspector.mdx#looking-inside-the-app-with-the-appium-inspector). The IDs differ
  per question (location has "While using the app" instead of "Allow") and can differ per Android version
  and manufacturer. They don't depend on the language.
- **iOS** often leaves the dialog out of the element tree: you see it in the screenshot, but no
  locator finds it. `Click Alert Button` does reach it. It needs the exact text on the button,
  which follows the **language of the device**, and Apple writes "Don’t" with a curly apostrophe.

Test the answer "no" as well. Many teams only ever tap **Allow**, while an app that keeps asking, or
that shows an empty screen without an explanation, is a common complaint. After a "no", the system may
not ask again, so give each of these tests a clean start: clear the app's data on Android, and use
`mobile: resetPermission` on iOS.

```robot
*** Test Cases ***
App Explains Why It Needs Photos
    Add Photo To Note
    Deny Permission
    Wait For Screen    ${PHOTO_PERMISSION_EXPLANATION}
```

## When something interrupts the app

Users switch apps, turn their phone and walk into a lift. The app has to survive that, usually
without losing what the user was doing. These tests have no equivalent on the web, and they find bugs
that a tester on a quiet emulator never sees.

```robot title="tests/interruptions.robot"
*** Settings ***
Resource          common.resource
Suite Setup       Run Keywords    Open PocketNotes    AND    Log In If Needed
Suite Teardown    Close Application
Test Setup        Reset App To Note List


*** Test Cases ***
Unsaved Note Survives A Switch To Another App
    Start Note    Shopping list
    Background Application    5
    Editor Should Contain Title    Shopping list

Unsaved Note Survives Rotation
    Start Note    Shopping list
    Landscape
    Editor Should Contain Title    Shopping list
    Wait For Screen    ${EDITOR_SAVE}
    [Teardown]    Portrait

Saved Note Survives A Restart
    Create Note    Shopping list    Milk, bread, coffee
    Terminate Application    ${APP_ID}
    Activate Application    ${APP_ID}
    Note Should Be In The List    Shopping list


*** Keywords ***
Start Note
    [Arguments]    ${title}
    Tap    ${NOTE_LIST_ADD}
    Type Into    ${EDITOR_TITLE}    ${title}

Editor Should Contain Title
    [Arguments]    ${title}
    Wait For Screen    ${EDITOR_TITLE}
    Element Text Should Be    ${EDITOR_TITLE}    ${title}
```

**Background.** `Background Application` sends the app to the background, waits, and brings it back.
That is the friendly version: the system can also **stop** an app in the background when it needs
memory. `Terminate Application` followed by `Activate Application` comes close to that. Agree with the product
owner what should survive: a saved note always, a half-written one perhaps not.

**Rotation.** On Android, the system rebuilds the whole screen by default when the phone turns, and
text that the app didn't keep is gone. In landscape there is also much less height, so a button can
end up under the keyboard or off the screen. That is why the test checks the save button too. On iOS,
the screen only turns if the app supports it. Turn the device back in the teardown, or every later test
runs in landscape.

### Losing the connection

On an Android emulator you can switch off the network:

```robot
*** Test Cases ***
Note Written Offline Is Saved
    [Tags]    android-only
    Set Network Connection Status    0      # no wifi, no mobile data
    Create Note    Shopping list    Milk, bread, coffee
    Note Should Be In The List    Shopping list
    Wait For Screen    ${OFFLINE_MESSAGE}
    [Teardown]    Set Network Connection Status    6      # wifi and mobile data
```

:::caution[Don't cut off your own test]
If the test talks to the phone over wifi, switching that off also ends the Appium session. Use an
emulator or a USB cable. Even then, the driver documentation warns that Android may stop Appium's helper app
when the network changes. Keep these tests in a suite of their own, so a lost session doesn't take other tests
with it.
:::

On iOS there is no command for this, because Apple doesn't offer one. Simulate it outside the phone
instead: let a proxy between the app and the backend drop the requests, or ask for a switch in the
test build.

### Opening the app from a link

A notification, an email or a QR code can open the app on a specific screen: a **deep link**. The app then
skips its normal start, which is where bugs hide: the user isn't logged in, or the Back button has
nowhere to go.

```robot
Open Deep Link
    [Arguments]    ${url}
    IF    '${PLATFORM}' == 'android'
        Execute Script    mobile: deepLink    url=${url}    package=${APP_ID}
    ELSE
        Execute Script    mobile: deepLink    url=${url}    bundleId=${APP_ID}
    END
```

Test a link in three situations: while the app is open, while it is stopped
(`Terminate Application` first), and while the user is logged out. On iOS this needs version 16.4 or newer.

Deep links are also a shortcut. A test about editing can open `pocketnotes://note/42` directly, instead of
scrolling through the list first.

## Choosing devices for these tests

What you find on this page depends on the device. You don't need many, but choose ones that differ:

- **A small phone**, where the keyboard and large texts push buttons off the screen.
- **A tablet**, if you support it: lists show more rows, and the layout is often different.
- **The oldest and the newest OS version you support.** Permission dialogs in particular change
  between versions. Android, for example, only asks for permission to send notifications since
  version 13.
- **A phone from another Android manufacturer** than Google, because manufacturers change dialogs and
  stop background apps in their own way. For this you need a real device.

Run the whole suite on one device, and only the tests from this page on the others.

## Checklist for a new test

- [ ] After a gesture, the test waits for its result.
- [ ] Gestures work on an element or on a part of the screen, not on fixed coordinates.
- [ ] The test doesn't assume that a button is reachable while the keyboard is open.
- [ ] Permissions are granted beforehand, or the test answers the dialog itself.
- [ ] Rotation and network are restored in the teardown.
- [ ] The test ran on both platforms, or has a tag that says why not.

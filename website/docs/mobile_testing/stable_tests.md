---
sidebar_label: Stable tests
title: Writing stable mobile tests
sidebar_position: 8
---

Mobile tests have a reputation for being flaky: they pass, then fail, then pass again without
anyone changing anything. Most of that flakiness comes from a handful of patterns in how tests
wait for and look at the screen. This page describes them, with what you see, why it happens,
and how to fix it.

The examples use [AppiumLibrary](choosing_a_library.md#appiumlibrary), but the patterns apply
to any library that holds references to elements on a screen that keeps changing.

## Why mobile screens are hard to test

Appium finds elements in a snapshot of the app's element tree. On a mobile app that tree
changes all the time:

- **Screens animate in and out.** During a transition the tree is rebuilt, sometimes several
  times, while the test is already looking for elements.
- **Lists render lazily.** Only the items near the visible area exist; the rest appear while
  scrolling.
- **Frameworks redraw freely.** React Native, Flutter and Compose recreate views whenever data
  changes, which invalidates the elements a test found a moment ago.

When an element the test found has been replaced in the meantime, Appium reports a **stale
element**: `StaleElementReferenceException`, or on Android sometimes an error that mentions
`StaleObjectException`. The element is usually still there, as a new object. The test just
holds the old one.

## Pattern 1: waiting on a screen that is still animating in

**Symptom.** A wait right after a navigation fails with a stale element error, although the
screenshot in the log shows the element on screen. It happens in some runs and not in others.

**Cause.** In AppiumLibrary, `Wait Until Element Is Visible` retries while the element isn't
found or isn't visible, but it **stops** on any other error. If the screen redraws while the
wait checks the element, the stale element error ends the wait straight away. This happens
most right after navigating, because that is when screens animate.

**Fix.** Use a wait that tries again on a stale element, within the same timeout:

```robot
*** Settings ***
Library     DateTime


*** Keywords ***
Wait For Screen
    [Documentation]    Waits until the element is visible. Tries again when the screen
    ...    redraws during the wait, but never past the original timeout.
    [Arguments]    ${locator}    ${timeout}=10s
    ${seconds}    Convert Time    ${timeout}
    ${deadline}    Evaluate    time.monotonic() + ${seconds}
    WHILE    True
        ${left}    Evaluate    max(${deadline} - time.monotonic(), 0)
        TRY
            Wait Until Element Is Visible    ${locator}    timeout=${left}
            RETURN
        EXCEPT    *Stale*    type=glob    AS    ${error}
            IF    ${left} == 0    Fail    ${error}
            Log    Screen redrew during the wait, trying again: ${error}
            # Not a wait for the app: limits the retries while the screen keeps redrawing.
            Sleep    200ms
        END
    END
```

Three details matter:

- It catches **only stale errors**. An element that is really missing still fails with the
  normal "did not match any elements" message.
- It stays **within the original timeout**. A missing element costs `${timeout}`, not a
  multiple of it.
- It **logs** every retry, so you can see in the log how often the screen redrew under a wait.

Waiting for something to **disappear**, such as a dialog closing, is different. `Wait Until Page
Does Not Contain Element` only checks whether the element can be found, and doesn't use it, so
there is nothing to go stale:

```robot
Wait Until Gone
    [Arguments]    ${locator}    ${timeout}=10s
    Wait Until Page Does Not Contain Element    ${locator}    timeout=${timeout}
```

On iOS, an element that is no longer visible can stay in the element tree. This wait then times out.
For such an element, use `Expect Element    ${locator}    not visible` instead. Don't use that one
everywhere: it fails when the element is gone completely.

:::tip[A built-in alternative]
`Expect Element` (AppiumLibrary 3.x) checks a state (`visible`, `not visible`, `enabled`,
`disabled`) and retries on **any** error until its timeout, stale elements included:
`Expect Element    ${NOTE_LIST}    visible    timeout=10s`. It doesn't distinguish stale from
other errors, but for a visibility wait that is usually fine.
:::

The same keyword as a small Python library, if you prefer to keep such helpers in Python:

```python title="StableWaits.py"
import time

from robot.api.deco import keyword, library
from robot.libraries.BuiltIn import BuiltIn
from robot.utils import timestr_to_secs


def _is_stale(error):
    # Depending on driver and client version the error is a StaleElementReferenceException
    # or a generic error whose message names the stale object, so match on the text.
    return "stale" in f"{type(error).__name__} {error}".lower()


@library(scope="GLOBAL")
class StableWaits:
    @keyword
    def wait_for_screen(self, locator, timeout="10s"):
        """Waits until the element is visible, trying again when it goes stale,
        within the same timeout."""
        appium = BuiltIn().get_library_instance("AppiumLibrary")
        deadline = time.monotonic() + timestr_to_secs(timeout)
        while True:
            left = max(deadline - time.monotonic(), 0)
            try:
                appium.wait_until_element_is_visible(locator, timeout=left)
                return
            except Exception as error:
                if not _is_stale(error) or left == 0:
                    raise
                # Limits the retries while the screen keeps redrawing.
                time.sleep(0.2)
```

## Pattern 2: holding element handles across a redraw

**Symptom.** A loop over a list of elements fails halfway with a stale element error.

**Cause.** `Get Webelements` returns references to the elements that exist at that moment. The
next redraw, for example because the list updated or the app opened another screen, invalidates
all of them.

```robot
# Wrong: the first tap changes the screen, so the next reference is stale
${notes}    Get Webelements    ${NOTE_ITEMS}
FOR    ${note}    IN    @{notes}
    Click Element    ${note}
    Go Back
END

# Right: each note is looked up by its own test ID, right before it is used
FOR    ${note_id}    IN    @{NOTE_IDS}
    Tap    id=note-item-${note_id}
    Go Back
END
```

The test knows the IDs because it created the notes itself, for example
[through the backend](suite_design.mdx#test-data-through-the-backend-not-the-ui).

**The rule:** treat an element reference as expired as soon as the test interacts with the
app again. Look elements up when you use them, and don't keep references in variables.

:::caution[Counting elements counts what is on screen]
Counting doesn't go stale, but it can still give a wrong answer. Most mobile lists only contain
the rows near the visible part (see [What exists before you scroll](gestures_keyboard_dialogs.md#what-exists-before-you-scroll)),
so `Get Matching Xpath Count` returns fewer notes than there are, and a different number on a
phone than on a tablet. Check for one specific note, or check the total through the backend.
:::

## Pattern 3: turning a stale element into a wrong answer

**Symptom.** A test makes a wrong decision: it scrolls when the element was already visible,
logs in again when it was already logged in, or skips a step. The failure then shows up later,
somewhere that looks unrelated.

**Cause.** A "probe" that asks "is this on screen?" and treats every error as "no":

```robot
# Wrong: a stale element is reported as "not visible"
TRY
    Expect Element    ${locator}    visible    timeout=0.5s
    VAR    ${visible}    ${True}
EXCEPT
    VAR    ${visible}    ${False}
END
```

A stale element means the question couldn't be answered, not that the answer is no. Acting on
the wrong answer causes trouble later: the test scrolls although the element was already in
view, the element ends up behind a toolbar, and a tap a few steps later hits the toolbar
instead.

**Fix.** Only treat "not found" and "not visible" as "no", and check again on a stale element:

```robot
Is Visible Now
    [Documentation]    Returns whether the element is visible right now. A stale element
    ...    is checked again instead of being reported as not visible.
    [Arguments]    ${locator}
    FOR    ${attempt}    IN RANGE    3
        TRY
            Expect Element    ${locator}    visible    timeout=0.3s    retry_interval=0.1s    loglevel=NONE
            RETURN    ${True}
        EXCEPT    *Stale*    type=glob
            CONTINUE
        EXCEPT    *did not match any elements*    *to be visible*    type=glob
            RETURN    ${False}
        END
    END
    Fail    Element '${locator}' kept going stale.
```

`loglevel=NONE` stops `Expect Element` from writing the whole element tree to the log every
time the answer is "no", and the short timeout keeps the probe quick. A probe for an element
that isn't there is still not free: [Speed and measuring](speed_and_measuring.md#checks-that-answer-no)
shows what it costs and how to make it cheaper.

**The rule:** every `EXCEPT` around a check names the errors it handles. A catch-all branch
turns errors you didn't expect into answers you didn't mean.

## Pattern 4: retrying on any failure

**Symptom.** Failing tests take minutes to fail.

**Cause.** A retry wrapper around a wait:

```robot
# Wrong: a missing element costs 3 × 10 seconds, plus the pauses
Wait Until Keyword Succeeds    3x    1s    Wait Until Element Is Visible    ${locator}    timeout=10s
```

It is often added to get rid of stale element errors. But it also repeats the wait for a wrong
locator or a screen that never appears, and then a real failure takes three times as long.

**Fix.** Only a redraw is worth another try. `Wait For Screen` from pattern 1 does that within the
original timeout.

## Pattern 5: swipe and sleep instead of waiting

**Symptom.** Tests that scroll to an item fail now and then because the item isn't there yet,
or they are slow because of fixed pauses.

**Cause.** A swipe of a guessed length, followed by a guessed pause:

```robot
# Wrong: guesses that one swipe is far enough and one second is long enough
Swipe By Percent    50    80    50    30
Sleep    1s
Wait Until Element Is Visible    ${NOTE_ITEM_40}
```

Long lists only create the rows around the visible part. Whether one swipe brings the row
you need into existence depends on row heights, screen size and rendering speed, so any fixed
distance and pause is a guess that is sometimes wrong.

**Fix.** Check after every swipe, and stop as soon as the element is there:

```robot
Scroll To
    [Documentation]    Swipes up until the element is visible, checking after every swipe.
    [Arguments]    ${locator}    ${max_swipes}=10
    FOR    ${swipe}    IN RANGE    ${max_swipes}
        ${visible}    Is Visible Now    ${locator}
        IF    ${visible}    RETURN
        Swipe Up
    END
    ${visible}    Is Visible Now    ${locator}
    IF    not ${visible}    Fail    Element '${locator}' not found after ${max_swipes} swipes.

Swipe Up
    [Documentation]    Swipes from 75% to 35% of the screen height.
    ${width}     Get Window Width
    ${height}    Get Window Height
    Swipe    start_x=${width // 2}    start_y=${height * 75 // 100}
    ...    end_x=${width // 2}    end_y=${height * 35 // 100}    duration=500ms
```

:::caution[`Swipe By Percent` on iOS]
`Swipe Up` calculates the points itself, because `Swipe By Percent` in AppiumLibrary 3.2.1 works
differently per platform. On Android it swipes to the end point you give. On iOS it passes the
*distance* as the end point, so the swipe goes to the wrong place.
:::

The drivers also have their own scroll commands, which are often faster; see
[Scrolling and elements outside the screen](gestures_keyboard_dialogs.md#scrolling-and-elements-outside-the-screen).
And as a general rule: **never use `Sleep` to wait for the app**. Wait for the thing you need.

## Pattern 6: a tap that "works" but does nothing

**Symptom.** The log says the tap succeeded, but the next screen never appears. Tapping again
doesn't help.

**Cause.** The tap landed on something else. On Android, Appium taps the **centre of the visible
part** of the element, and doesn't check what is drawn on top of it. If a toolbar, the keyboard
or a toast covers that point, that is what gets the tap, and Appium still reports success. On
iOS, XCTest chooses a point that it considers tappable, so the same situation can behave
differently there. Either way, tapping again goes to the same wrong place.

**Fix.** Make sure the element is fully on screen and not covered before tapping: scroll it
into the middle of the screen, [close the keyboard](gestures_keyboard_dialogs.md#the-keyboard-covers-the-screen), wait for
overlays to go away. If the tappable element is a small part of a larger view (for example a
header that expands a section), ask the developers for a test ID on the part that actually
responds to taps. More retries are never the fix here.

## Putting it together: one place for waits and taps

Collect these keywords in one resource file, and use them instead of the library keywords
everywhere else, as described in [Suite design](suite_design.mdx#keyword-layers):

```robot title="resources/waits.resource"
*** Settings ***
Library     AppiumLibrary    timeout=10s
Library     DateTime


*** Keywords ***
Tap
    [Arguments]    ${locator}
    Wait For Screen    ${locator}
    Click Element    ${locator}

Type Into
    [Arguments]    ${locator}    ${text}
    Wait For Screen    ${locator}
    Clear Text    ${locator}
    Input Text    ${locator}    ${text}

# Wait For Screen, Wait Until Gone, Is Visible Now, Scroll To and Swipe Up as shown above
```

When a new source of flakiness turns up, you fix it in this file, and every test benefits.

## Finding the real cause of a failure

When something goes wrong on a phone, the message is nearly always about an element: "did not match
any elements". The real cause is often the app or the device. Appium doesn't tell you that the app has
crashed; it reports that the button you asked for isn't there.

So **look at the screenshot in `log.html` first**:

| The screenshot shows | What happened | What to do |
| --- | --- | --- |
| The home screen of the phone | The app crashed, or was closed | Read the device log: `adb logcat` on Android, the crash report in Xcode on iOS. Report the crash |
| A system dialog over the app | A permission question or a system message | See [System dialogs and permissions](gestures_keyboard_dialogs.md#system-dialogs-and-permissions) |
| The login or welcome screen | The app's data was cleared, or the session expired | See [Bringing the app to a known state](suite_design.mdx#bringing-the-app-to-a-known-state) |
| The previous screen | The tap did nothing | [Pattern 6](#pattern-6-a-tap-that-works-but-does-nothing) |
| The right screen, with the element | The screen was redrawn, or the locator is wrong for this platform | [Pattern 1](#pattern-1-waiting-on-a-screen-that-is-still-animating-in), or try the locator in the Inspector |
| The right screen, without the element | It is further down, or under the keyboard | [Scrolling and elements outside the screen](gestures_keyboard_dialogs.md#scrolling-and-elements-outside-the-screen) |
| A spinner or an empty list | The app is waiting for the backend | Check the backend and the network of the device |

You can let the test recognise a crash itself. Both drivers can tell whether the app is in the
foreground, which is state `4`:

```robot
Report If The App Is Gone
    IF    '${PLATFORM}' == 'android'
        ${state}    Execute Script    mobile: queryAppState    appId=${APP_ID}
    ELSE
        ${state}    Execute Script    mobile: queryAppState    bundleId=${APP_ID}
    END
    IF    ${state} != 4    Fail    The app is not in the foreground: it crashed, or something closed it.
```

Use it as `Test Teardown    Run Keyword If Test Failed    Report If The App Is Gone`. The message is
added to the failed test, so you see in the report which failures are crashes.

With several layers of keywords, the error can also come from a deeper keyword than you expect.
[Parsing Test Results](../parsing_results.md#finding-where-a-test-really-failed) has a script that shows
where each test failed.

Not sure whether a test is flaky? Run it several times **on the same device**; see
[Measuring flakiness on devices](speed_and_measuring.md#measuring-flakiness-on-devices).

## Checklist for reviewing a new test

- [ ] No `Sleep` used to wait for the app.
- [ ] No element references (`Get Webelements`) kept in variables.
- [ ] No bare `EXCEPT` around a check; only "not found" or "not visible" mean "no".
- [ ] Waits after a navigation or a dialog use the stale-tolerant keywords.
- [ ] No retry wrapper (`Wait Until Keyword Succeeds`) around a wait.
- [ ] Scrolling checks after every swipe instead of guessing a distance, and stops at the end of the list.
- [ ] Before a tap, the test waited for **visible**, not just present in the tree.
- [ ] Locators follow the [locator checklist](locators_and_inspector.mdx#checklist-for-a-new-locator).
- [ ] The test passes several runs in a row, not just once.

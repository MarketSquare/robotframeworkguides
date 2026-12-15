---
sidebar_label: Stable tests
title: Writing stable mobile tests
sidebar_position: 7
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
the rows near the visible part (see [What exists before you scroll](#what-exists-before-you-scroll)),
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

**Symptom.** Failing tests take minutes to fail. The run time swings a lot between runs,
depending on how many tests fail.

**Cause.** A retry wrapper around a wait:

```robot
# Wrong: a missing element costs 3 × 10 seconds, plus the pauses
Wait Until Keyword Succeeds    3x    1s    Wait Until Element Is Visible    ${locator}    timeout=10s
```

This retries everything: a stale element (worth retrying), but also a wrong locator or a screen
that never appears (not worth retrying). A real failure now takes three times as long, and if
the retries do hide a problem, nobody notices it.

**Fix.** Decide which error is worth another try, and give that error another try inside the
original timeout, as `Wait For Screen` above does. A retry around everything is a sign that
nobody knows why the step fails, and that is the thing to find out.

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
[Scrolling and elements outside the screen](#scrolling-and-elements-outside-the-screen) below.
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
into the middle of the screen, [close the keyboard](#the-keyboard-covers-the-screen), wait for
overlays to go away. If the tappable element is a small part of a larger view (for example a
header that expands a section), ask the developers for a test ID on the part that actually
responds to taps. More retries are never the fix here.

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
  element.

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
[pattern 5](#pattern-5-swipe-and-sleep-instead-of-waiting) is more predictable.

The `Get Webelement` calls above hold a reference to the list itself, not to its rows. The rows
change while scrolling; the list normally stays. If the list does go stale in your app, look it
up again inside the loop, as [pattern 2](#pattern-2-holding-element-handles-across-a-redraw)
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
  as the `Swipe Up` keyword does (75% to 35% of the height).
- **Scroll back up when needed.** After a test scrolled down, the next action may need an
  element near the top. Reset the app (see [Suite design](suite_design.mdx#bringing-the-app-to-a-known-state))
  or scroll up explicitly; don't assume where the list is.

### The keyboard covers the screen

After typing into a field, the next field or button may be under the on-screen keyboard.
`Is Keyboard Shown` tells you whether it is open. How to close it differs per platform:

- **Android:** `Hide Keyboard` closes it.
- **iOS:** iPhone keyboards often have no key to close them, and then `Hide Keyboard` **fails**. Do
  what a user would do: tap an empty part of the screen, swipe down, or press the key that
  submits the form. iPad keyboards usually do have such a key.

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

Before you call a test flaky and start adding waits, find out **where** it really failed. The
message at the top of a failed test is the message of the last error, which is often several
keyword levels away from the cause. A test that fails with a stale element error "in the note
editor" may actually have failed while still on the note list.

The deepest failing keyword is where the error was thrown. This script prints it for every
failed test in an `output.xml`:

```python title="failure_sites.py"
import sys

from robot.api import ExecutionResult, ResultVisitor
from robot.result import Keyword


def failure_path(item):
    # Follow the last failing child: earlier failures were absorbed by retries.
    path = [item]
    while True:
        failed = [c for c in getattr(path[-1], "body", []) if getattr(c, "status", None) == "FAIL"]
        if not failed:
            return path
        path.append(failed[-1])


class ThrowSites(ResultVisitor):
    def end_test(self, test):
        if test.status != "FAIL":
            return
        for part in (test.setup, *test.body, test.teardown):
            if part and part.status == "FAIL":
                path = failure_path(part)
                names = [step.name for step in path if isinstance(step, Keyword)]
                print(test.name)
                print("  test message:", test.message)
                print("  failed in:   ", " > ".join(names))
                print("  message:     ", path[-1].message)
                break


ExecutionResult(sys.argv[1]).visit(ThrowSites())
```

```bash
python failure_sites.py results/output.xml
```

```text
Create Note With Long Title
  test message: StaleElementReferenceException: stale element reference
  failed in:    Create Note > Open Editor > Wait For Screen > Fail
  message:      StaleElementReferenceException: stale element reference
```

Use Robot Framework's result API, as above, rather than parsing `output.xml` with a generic
XML library: it gives you statuses, messages and the keyword structure directly. See
[Robot Framework API](../extending_robot_framework/listeners_prerun_api/rf-api.md) for more.

## Flaky, broken, or a bug in the app?

Not every red test is flaky. Before fixing anything, sort the failures:

| Kind | How to recognise it | What to do |
| --- | --- | --- |
| **Flaky** | Passes and fails on the **same build**, across several runs | Find the pattern on this page that causes it. |
| **Broken test** | Fails the same way in **every** run | Fix the test, or delete it. It costs time in every run and teaches people to ignore red. |
| **App behaviour** | Fails every run because the app does something the test doesn't expect | A question for the product owner: is it a bug, or is the test wrong? |
| **Environment** | Many unrelated tests fail at once, often on their first step | Look at what changed outside the tests: the build, the backend, a previous suite's leftovers, the device. |

A test is only flaky if it has **both passed and failed** on the same build. You need several
runs to know: one red run says nothing about flakiness. [Speed and measuring](speed_and_measuring.md)
shows how to measure it, including the retries that a passing test hides.

Don't judge a fix by one or two runs either. If a test failed in 1 of 4 runs before a change
and 2 of 4 after, that is noise, not a result. Compare over enough runs to see a real
difference.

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

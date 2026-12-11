---
sidebar_label: Speed and measuring
title: Speed and measuring
sidebar_position: 8
---

A mobile suite gets slow without anyone noticing: a second here for a wait, ten seconds there
for a reset, a minute for each failing test. This page shows how to find out where your suite
spends its time and how flaky it really is, using the `output.xml` that every run produces and
two existing tools: [RobotFramework Metrics](../reporting_test_results/robot_framework_metrics.md)
for a single run, and [RobotFramework Dashboard](../reporting_test_results/robot_framework_dashboard.md)
for many runs over time.

Measure before you optimise. The time often goes somewhere other than where you'd expect.

## Where the time usually goes

| Where | Why it costs time |
| --- | --- |
| **Setup per test** | Starting sessions, restarting the app, logging in, checking that the app is in the right state. Multiplied by every test, this is often the biggest single block. |
| **Waiting** | Most of a mobile test is waiting for screens. That is expected; a wait that takes long every time points at a slow screen, not a slow test. |
| **Looking for elements that aren't there** | When a locator doesn't match, Appium searches the whole element tree before giving up. A probe for an element that never exists (because a test ID is missing, or the locator is wrong) is slow every single time. |
| **Failing tests** | A failing test waits its full timeout, often several times. Retry wrappers multiply that. Ten failing tests can cost more than a hundred passing ones. |
| **The app itself** | A screen that takes two seconds to render costs two seconds in every test that visits it. No test change can fix that; it's information for the developers. |

## One run: RobotFramework Metrics

[RobotFramework Metrics](https://github.com/adiralashiva8/robotframework-metrics) turns an
`output.xml` into an HTML report with suite, test and keyword statistics.

```bash
pip install robotframework-metrics
robotmetrics --inputpath results/ --output output.xml
```

For a mobile suite, the **keyword** table is the interesting part. For every keyword it shows
how often it ran, how often it failed, and its minimum, maximum and average duration
(checked with version 3.7.0):

- **Sort by average and maximum duration** to find slow steps. A wait with a high average on
  every run points at a slow screen; a high maximum with a low average points at an occasional
  delay.
- **There is no total column.** Multiply the count by the average to see what a keyword costs
  per run: a keyword that runs 600 times at half a second costs more than one that runs twice
  at twenty seconds, and the table doesn't sort that way by itself.
- **Durations include the keywords inside.** A business keyword such as `Create Note` contains
  all the waits and taps it calls, so your own high-level keywords naturally come out slow.
  Look at the library keywords (`Wait Until Element Is Visible`, `Click Element`) to see where
  the time is really spent. Wrappers from BuiltIn, such as `Wait Until Keyword Succeeds`, are
  left out of the report by default (`--ignorelib`).
- **The fail count includes failures that didn't fail the test.** A wait that failed inside a
  retry, or a probe that answered "no", is counted, even if the test passed. Many failures for
  a wait keyword in a suite that passes are retries absorbing problems: time spent, and worth
  a look.

## Many runs: RobotFramework Dashboard

[RobotFramework Dashboard](https://github.com/timdegroot1996/robotframework-dashboard) collects
the results of many runs in a database and builds an interactive dashboard from it: pass and
fail over time, durations, the most failing tests, flaky tests, and keyword times across runs.

```bash
pip install robotframework-dashboard
robotdashboard -o results/output.xml -d results/dashboard.db -n results/dashboard.html
```

Run it after every suite run (for example as the last step of your CI job), with the same
database file, so the history builds up. To load the results of earlier runs in one go, point
it at a folder with `-f results/`. Its keyword statistics include the total time per keyword
and the resource file the keyword came from, which helps to see which part of your suite is
expensive.

### Measuring flakiness

A test is flaky when it **both passes and fails on the same build**. One run can't tell you
that, and a rerun of failed tests hides it. Run the same suite several times against the same
build and add every `output.xml` to the dashboard:

```bash
for run in 1 2 3 4 5; do
    robot --output results/run$run/output.xml tests/
    robotdashboard -o results/run$run/output.xml -d results/dashboard.db -n results/dashboard.html
done
```

The dashboard's flaky-test view then shows the tests that flip between pass and fail. Sort the
failures into two groups:

- **Flaky** tests pass in some runs and fail in others. These are what the patterns on the
  [Stable tests](stable_tests.md) page are about. Use the `failure_sites.py` script from that
  page on the failing runs to see where they broke.
- **Broken** tests fail in every run. Fix them or delete them. They aren't flaky, and no amount
  of waiting will help.

How many runs you need depends on how flaky a test is. A test that fails one run in twenty will
look stable in five runs. Run more often for tests you are actively fixing, and judge a fix by
the same number of runs before and after.

## Reading the numbers

**A large setup share.** Look at what the setup does in every test. Is a slow fallback, such as
a full new session, kicking in more often than it should? The reset pattern in
[Suite design](suite_design.mdx#bringing-the-app-to-a-known-state) logs a warning each time it
falls back; count those warnings. An unreliable state check that triggers the slow path for
every test can cost more than everything else together, while every test still passes.

**One wait that is slow everywhere.** Compare it with other elements on the same screen. If the
navigation bar of a screen appears almost at once and the content only seconds later, the screen
is slow to render. That is an app performance issue: report it, and don't try to tune the wait.

**Many failures for a wait or probe in passing tests.** Either a probe looks for something that
usually isn't there (fine, but every miss costs a full tree search), or a locator never matches
and the test only passes because of a fallback. A locator that *never* matches is pure waste:
fix it, or ask for the missing test ID.

**Stale element errors that were retried.** With the stale-tolerant keywords from
[Stable tests](stable_tests.md), these are expected: the keyword caught the redraw and tried
again. A stale error that **failed** a test is a stability problem, even if a rerun hid it. A
sudden increase in retried ones is worth a look, because it often follows a change in the app's
animations or list rendering.

:::note Retried failures measure cost, not stability
The two are related less than you'd think. A test can absorb dozens of failures per run and
pass every time, because the same slow screen is handled the same way each run. Another test
can absorb almost nothing and still fail one run in five. Use retried failures to find
**wasted time**, and results over several runs to find **flaky tests**.
:::

## Going further: your own analysis

The tools above answer most questions. Two things they don't show directly are which
**locators** the waiting time goes to, and which locators the absorbed failures belong to,
because they report per keyword, and inside a UI keyword such as `Tap` every locator is just
`${locator}`. When you need that, Robot Framework's result API makes a small script enough:

```python title="suite_time.py"
import re
import sys
from collections import Counter, defaultdict

from robot.api import ExecutionResult, ResultVisitor
from robot.result import Keyword

# Arguments are stored as written, so inside a UI keyword the locator is just ${locator}.
# Locators live in uppercase variables, so the nearest one up the call chain names the target.
LOCATOR_VARIABLE = re.compile(r"\$\{[A-Z][A-Z0-9_]*\}")


def seconds(item):
    return item.elapsed_time.total_seconds()


def timed_children(item):
    return [c for c in getattr(item, "body", []) if hasattr(c, "elapsed_time")]


class SuiteTime(ResultVisitor):
    def __init__(self):
        self.self_time = defaultdict(float)
        self.calls = Counter()
        self.phase = defaultdict(float)
        self.absorbed = Counter()
        self.wait_time = defaultdict(float)

    # end_test, not visit_test: overriding visit_test stops the visitor from going
    # into the test, and the numbers silently cover only suite setups and teardowns.
    def end_test(self, test):
        for part in (test.setup, test.teardown):
            if part:
                self.phase[part.type.lower()] += seconds(part)
        self.phase["test body"] += sum(seconds(c) for c in test.body if hasattr(c, "elapsed_time"))
        for part in (test.setup, *test.body, test.teardown):
            if part and hasattr(part, "elapsed_time"):
                self.walk(part, parent_passed=False, target="")

    def walk(self, item, parent_passed, target):
        children = timed_children(item)
        if isinstance(item, Keyword):
            found = [m for a in item.args for m in LOCATOR_VARIABLE.findall(str(a))]
            target = found[0] if found else target
            # Self time: what the keyword spent itself, not what its children spent.
            # Summing total time per keyword counts the same seconds once per nesting level.
            own = seconds(item) - sum(seconds(c) for c in children)
            self.self_time[item.name] += own
            self.calls[item.name] += 1
            if item.name.startswith(("Wait ", "Expect ")):
                self.wait_time[target] += own
            deepest = not any(getattr(c, "status", None) == "FAIL" for c in children)
            if item.status == "FAIL" and parent_passed and deepest:
                reason = "stale" if "stale" in item.message.lower() else item.message.split(":")[0][:60]
                self.absorbed[(item.name, target, reason)] += 1
        passed = parent_passed or getattr(item, "status", None) == "PASS"
        for child in children:
            self.walk(child, passed, target)


result = ExecutionResult(*sys.argv[1:])
stats = SuiteTime()
result.visit(stats)
total = result.suite.elapsed_time.total_seconds()

print(f"Run: {total:.1f}s")
for phase, secs in sorted(stats.phase.items(), key=lambda p: -p[1]):
    print(f"  {phase:<10} {secs:8.1f}s  {secs / total:5.0%}")

print("\nSelf time per keyword (top 10):")
for name, secs in sorted(stats.self_time.items(), key=lambda k: -k[1])[:10]:
    print(f"  {secs:8.1f}s  {stats.calls[name]:5}x  {name}")

print("\nWait time per locator (top 10):")
for target, secs in sorted(stats.wait_time.items(), key=lambda t: -t[1])[:10]:
    print(f"  {secs:8.1f}s  {target}")

print("\nFailures absorbed by a passing parent (top 10):")
for (name, target, reason), count in stats.absorbed.most_common(10):
    print(f"  {count:5}x  {name}  {target}  ({reason})")
```

```bash
python suite_time.py results/output.xml
```

```text
Run: 1260.0s
  setup         402.5s    32%
  test body     841.3s    67%
  teardown       16.2s     1%

Self time per keyword (top 10):
     512.8s    610x  Wait Until Element Is Visible
     188.4s    240x  Expect Element
     102.6s    455x  Click Element
      61.0s     50x  Activate Application
     ...

Wait time per locator (top 10):
     174.3s  ${NOTE_LIST}
      49.7s  ${EDITOR_TITLE}
     ...

Failures absorbed by a passing parent (top 10):
     31x  Wait Until Element Is Visible  ${NOTE_LIST}  (Element locator '...' did not match any elements after 10 seconds)
      8x  Wait Until Element Is Visible  ${EDITOR_SAVE}  (stale)
     ...
```

(Illustrative numbers.) The script attributes time to the nearest **uppercase variable** in the
call chain, such as `${NOTE_LIST}`, because `output.xml` stores arguments as they were written,
not their values. That works when locators live in variables, as described in
[Locators and Appium Inspector](locators_and_inspector.mdx#one-test-two-platforms).

Two traps if you write such a script yourself:

- **Overriding `visit_test` stops the visitor.** In a `ResultVisitor`, `visit_test` is the
  method that walks into a test. Override it without calling the original, and the keywords
  inside tests are never visited. The script still prints numbers, just much too small ones,
  and nothing tells you so. Use `end_test` (or `start_test`), as above.
- **Nested keywords count the same seconds several times.** When keyword A calls B, which
  calls C, the time C spends is part of the total of A, B and C. Adding up totals per keyword
  name therefore puts generic wrappers such as `Run Keyword And Ignore Error` at the top of the
  list. Self time subtracts the children, so every second is counted once.

## What to do with the results

Rank possible improvements by the seconds they return per run, not by how interesting they are.
A typical list, after one measuring session:

| Change | Kind |
| --- | --- |
| Make the reset check stale-tolerant, so the slow fallback stops firing | Test change |
| Fix or delete the tests that fail in every run | Test change |
| Add a test ID to an element that tests keep probing for | App change |
| Ask the developers to look at the screen that is slow to render | App change |
| Replace a retry wrapper around a wait with a stale-tolerant wait | Test change |

Then measure again. The point of measuring is to see whether a change helped; without a
second measurement you only know that you changed something.

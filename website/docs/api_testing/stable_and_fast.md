---
sidebar_label: Stable and fast tests
title: Stable and fast API tests
sidebar_position: 6
---

API tests should be the most reliable tests you have: no browser, no animations, no rendering.
When they are flaky anyway, the cause is almost always one of a few patterns. This page lists
them, then shows how to make a suite fast and how to measure it.

## Why API tests get flaky

### Shared data

A test reads a record another test changed, counts items while another test adds one, or needs a
record that someone deleted. This is the most common cause by far, and it gets worse when tests
run in parallel or several pipelines share an environment.

**Fix:** let each test create and remove its own data, as [Suite design](suite_design.mdx#tests-that-own-their-data)
shows. Don't depend on fixed ids, on the number of records, or on the order of tests.

### Tests that depend on each other

Test B uses the booking test A created. Run B alone, or in a different order, or in parallel, and
it fails.

**Fix:** every test must pass when it runs alone: `robot --test "Price Of A Booking Can Be Changed" bookings.robot`.
Shared setup belongs in a setup keyword, not in another test.

### Changes that take a moment to show up

Many systems process a write in the background: a message queue, a search index, a cache, a
replica database. The `POST` returns `201`, but a `GET` right after it doesn't see the change yet.
Such a system is called *eventually consistent*: the change shows up after a short delay, not at
once.

**Fix:** wait for the state you expect, with a timeout, instead of reading once. Don't use `Sleep`:
it is either too short, and the test is flaky, or too long, and the suite is slow.

```robotframework
Update Booking    ${BOOKING_ID}    ${changed}
Wait Until Keyword Succeeds    10s    500ms    Booking Should Have Price    ${BOOKING_ID}    500
```

`Wait Until Keyword Succeeds` runs the keyword again, every 500 milliseconds, until it passes or
10 seconds are up. `Booking Should Have Price` is in the
[example resource file](/code-examples/api_testing/resources/booker_api.resource). Only use this
where the system is *meant* to be eventually consistent; elsewhere, a test that needs a retry
has found a bug.

### No timeouts

Without a `timeout`, a request to a server that accepts the connection but never answers waits
forever. The pipeline hangs until the CI system kills it, and the log shows nothing useful.

**Fix:** always set a timeout: `Create Session    api    ${URL}    timeout=10`. Pick a value well
above the normal response time, so a slow but working server doesn't fail tests. In RequestsLibrary
0.9.7 the timeout of the last `Create Session` applies to all sessions, so give every session the
same one, or pass `timeout=` to a request that needs a different value.

### Retries that hide problems

RequestsLibrary retries a request automatically when the **connection** fails: by default up to
three times, for `GET`, `PUT`, `DELETE`, `HEAD`, `OPTIONS` and `TRACE`. It doesn't retry `POST`
or `PATCH`, because sending those twice could create or change data twice. It doesn't retry on
error statuses unless you list them in `retry_status_list`.

That default is sensible. Be careful with more: retrying on `500` or `503` makes a suite green
while the service is failing for real users. If you do retry, for example on `503` while a test
environment restarts, keep the list short, and make sure retries show up in the log so they are
noticed.

### Rate limits and an unstable environment

Shared test environments are often small, and some APIs limit how many requests a client can send.
A suite that suddenly gets `429 Too Many Requests`, or `502` and `503` from a gateway, is usually
not failing because of the code under test.

**Fix:** find out what the environment can take, and run fewer tests in parallel if needed. Make
these failures easy to recognise: a smoke test at the start of the run that fails clearly when the
environment is down saves you from reading a hundred failures that all have the same cause.

## Making the suite fast

API tests are fast per test, but a large suite still adds up. The biggest gains:

- **Reuse the session.** Requests in one session reuse the TCP and TLS connection. Creating a
  session per request pays for a new connection every time.
- **Log in once per suite,** in the suite setup, not per test.
- **Create only the data a test needs,** through the API, not through a UI or a slow batch job.
- **Run tests in parallel.** [Pabot](https://pabot.org/) runs suites, or tests, in parallel
  processes:

  ```bash
  pip install robotframework-pabot
  pabot --processes 4 tests/
  pabot --processes 4 --testlevelsplit tests/    # split per test instead of per suite
  ```

  Parallel runs are safe only when tests own their data. Every suite still runs its own suite
  setup, so each one logs in. With `--testlevelsplit`, the suite setup runs once for every process
  that runs tests of that suite. Check that the API allows that many logins and sessions for one
  user. The
  [parallel execution](../parallel.mdx) page has more on Pabot.

## Measuring

**Response times.** Every response knows how long it took:

```robotframework
${response}    GET On Session    booker    /booking/${id}
Log    ${response.elapsed.total_seconds()} s
Should Be True    ${response.elapsed.total_seconds()} < 2    Response took too long
```

A check like this catches an endpoint that became much slower, but use generous limits: test
environments vary. Robot Framework is not a load testing tool. To find out how the API behaves
under load, use a tool made for that, such as [Locust](https://locust.io/) or
[k6](https://k6.io/), and keep your Robot Framework suite for functional checks.

**Where the suite spends its time.** Every keyword in `output.xml` has a start time and an
elapsed time. Sort the tests in `report.html` by elapsed time to find the slow ones, and open them
in `log.html` to see which requests or waits take the time.

**Flakiness.** A single run says little: a test that fails one run in twenty passes most of the
time. Run the suite several times on an unchanged system and count failures per test:

```bash
for i in $(seq 1 10); do robot --output run$i.xml --report NONE --log NONE tests/; done
```

On Windows, in PowerShell: `1..10 | ForEach-Object { robot --output run$_.xml --report NONE --log NONE tests/ }`.

A short script with Robot Framework's [result API](https://robot-framework.readthedocs.io/en/stable/autodoc/robot.result.html)
counts the failures per test:

```python title="count_failures.py"
import sys
from collections import Counter

from robot.api import ExecutionResult

runs, failures = Counter(), Counter()
for path in sys.argv[1:]:
    for test in ExecutionResult(path).suite.all_tests:
        runs[test.full_name] += 1
        if test.failed:
            failures[test.full_name] += 1

for name, count in failures.most_common():
    print(f"{count}/{runs[name]} failed: {name}")
print(f"{len(failures)} of {len(runs)} tests failed at least once")
```

```bash
python count_failures.py run*.xml
```

A test that sometimes fails on an unchanged system is flaky. Look for the patterns above: most of
the time it is shared data or a change that takes a moment to show up.

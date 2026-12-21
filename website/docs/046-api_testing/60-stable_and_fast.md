---
sidebar_label: Stable and fast tests
title: Stable and fast API tests
description: Remove the common causes of flaky API tests, speed up the suite and measure it.
tags: [api-testing, execution, best-practices]
content_type: how-to
status: current
applicable_versions: "written in December 2026 for Python 3.10+ and Robot Framework 7.4.1+"
---

API tests should be the most reliable tests you have: no browser, no animations, no rendering.
When they are flaky anyway, the cause is almost always one of a few patterns. This page lists
them, then shows how to make a suite fast and how to measure it.

## Why API tests get flaky

### Shared data

**Symptom.** A check on a value or a count fails now and then, mostly when tests run in parallel or
several pipelines use the same environment. Run alone, the test passes.

**Cause.** All tests talk to the same database. A test reads a record that another test changed, counts
items while another test adds one, or needs a record that an earlier test should have created. This is
the most common cause by far.

**Fix.** Let each test create and remove its own data, as [Suite design](/docs/api_testing/suite_design#tests-that-own-their-data)
shows. Don't depend on fixed ids, on the number of records, or on another test. To check, run the test
alone: `robot --test "Price Of A Booking Can Be Changed" bookings.robot`.

### Changes that take a moment to show up

**Symptom.** A `GET` right after a successful `POST` or `PUT` returns `404` or the old value. A second
later it is correct.

**Cause.** Many systems process a write in the background: a message queue, a search index, a cache, a
replica database. The API answers `201` before that is done. Such a system is called *eventually
consistent*: the change shows up after a short delay, not at once.

**Fix.** Wait for the state you expect, with a timeout, instead of reading once. Don't use `Sleep`:
it is either too short, and the test is flaky, or too long, and the suite is slow.

```robotframework
Update Booking    ${BOOKING_ID}    ${changed}
Wait Until Keyword Succeeds    10s    500ms    Booking Should Have Price    ${BOOKING_ID}    ${500}
```

`Wait Until Keyword Succeeds` runs the keyword again, every 500 milliseconds, until it passes or
10 seconds are up. `Booking Should Have Price` is in the
[example resource file](pathname:///code-examples/api_testing/resources/booker_api.resource). Only use this
where the system is *meant* to be eventually consistent; elsewhere, a test that needs a retry
has found a bug.

### No timeout, or a longer one than you think

**Symptom.** The pipeline hangs until the CI system stops it, or a test takes 40 seconds to fail with a
timeout of 10.

**Cause.** Without a `timeout`, RequestsLibrary waits forever for a server that accepts the connection
but never answers. With one, it still tries most requests three more times.

**Fix.** Always set a timeout, well above the normal response time, so a slow but working server doesn't
fail tests. [Timeouts and retries](/docs/api_testing/requests_and_responses#timeouts-and-retries) explains how the
timeout, the retries and several sessions work together.

### Retries that hide problems

**Symptom.** The suite is green, while users of the API see errors.

**Cause.** With `500` or `503` in `retry_status_list`, a request that fails twice and then works counts
as passed. The test no longer tells you that the service is unstable.

**Fix.** Leave error statuses out of the retries. If you need one, for example `503` while a test
environment restarts, keep the list short, and run with `--loglevel DEBUG` to see these retries: they
don't give a warning.

### Rate limits and an unstable environment

**Symptom.** Many tests fail at once with `429 Too Many Requests`, or with `502` or `503`.

**Cause.** Usually not the code under test. Some APIs limit how many requests a client can send, and
shared test environments are often small. `502` and `503` mostly come from the gateway in front of the API.

**Fix.** Find out what the environment can take, and run fewer tests in parallel if needed. A `GET`
that suddenly takes many seconds can be waiting because the API asked for it with a `Retry-After` header: see
[Timeouts and retries](/docs/api_testing/requests_and_responses#timeouts-and-retries). Start the run
with a smoke test that fails clearly when the environment is down. That saves you from reading a hundred
failures that all have the same cause.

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
  setup, so each one logs in. With `--testlevelsplit`, every test is a run of its own, so the suite
  setup, with the login in it, runs for every test. Add `--chunk` to run it once per process. Check that the API allows that many logins and sessions for one
  user. The
  [parallel execution](/docs/execution/parallel-execution) page has more on Pabot.

## Measuring

**Response times.** Every response knows how long the API took to answer:

```robotframework
${response}    GET On Session    booker    /booking/${id}
Should Be True    ${response.elapsed.total_seconds()} < 2    Response took too long
```

A check like this catches an endpoint that became much slower, but use generous limits: test
environments vary. Know what the number means:

- `elapsed` stops when the **headers** are in. For a large download, the time of the keyword in `log.html`
  is the real one.
- `elapsed` **includes retries**. A time just above your timeout, or a multiple of it, means that the first
  attempt got no answer.

Robot Framework is not a load testing tool. To find out how the API behaves under load, use a tool made
for that, such as [Locust](https://locust.io/) or [k6](https://k6.io/), and keep your Robot Framework
suite for functional checks.

**Slow tests.** Sort the tests in `report.html` by elapsed time, and open the slowest in `log.html`. In an
API suite, the time is usually in one of three places: logging in for every test, waiting for a change to
show up, or retries after a timeout.

**Flaky tests.** A test is flaky when it passes and fails on the **same version of the API**, so run the suite
several times between two deployments. [Robot Framework Dashboard](/docs/reporting/robot_framework_dashboard)
shows the results of many runs together.

| Result | What it usually means |
| --- | --- |
| Fails now and then, alone and in parallel | A change that takes a moment to show up, or a slow endpoint |
| Fails only in parallel | Shared data, or a rate limit |
| Fails from one moment on, in every run | A deployment changed the API, or the test data was reset |
| Fails in one environment only | Different settings, data or version of the API |

## Checklist for reviewing a new test

- [ ] The test passes when it runs alone, and creates the data it needs.
- [ ] It doesn't count records it doesn't own, or use a fixed id.
- [ ] No `Sleep`. It only waits where the system is meant to be eventually consistent.
- [ ] No error status in `retry_status_list` without a reason in a comment.
- [ ] Response time limits are generous.
- [ ] The test data is removed, also when the test fails.

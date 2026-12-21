---
sidebar_label: Choosing a library
title: Choosing a library for API testing
description: Compare the Robot Framework libraries for testing HTTP APIs, and pick one that fits your API and team.
tags: [api-testing, libraries]
content_type: explanation
status: current
applicable_versions: "written in December 2026 for Python 3.10+ and Robot Framework 7.4.1+"
---

Robot Framework needs a library to send HTTP requests. This page compares the options, so you
can pick one that fits your API and your team.

:::caution[Check the versions]
The findings on this page were **checked in December 2026** against the versions named in each
section. Check the release notes before you decide.
:::

## The options

| | RequestsLibrary | RESTinstance | Browser library | Spec-driven libraries |
| --- | --- | --- | --- | --- |
| **What it is** | General HTTP library, built on Python `requests` | Library for JSON APIs with built-in schema checks | Web testing library that can also send API requests | Generate tests from an OpenAPI (or GraphQL) description |
| **Version checked** | 0.9.7 | 1.8.0 | 21.1.0 | OpenAPI tools 2.1.0, SchemathesisLibrary 3.1.1 |
| **Style** | Send a request, get a response object, check it with any keyword | Send a request, then assert on JSON paths of the last response | Requests share cookies with the browser | The description of the API drives which requests are sent |
| **Best for** | Most API suites | JSON APIs where you want schema checks without extra code | Web tests that set up or check data through the API | Checking an API against its own contract, and finding edge cases |

Most teams start with **RequestsLibrary**: it is by far the most used, it handles any kind of
HTTP API, and the response is a plain Python object you can check with the keywords you already
know. The other options are worth a look when their strength matches your problem.

## RequestsLibrary

[RequestsLibrary](/docs/libraries/requests) wraps the Python
[requests](https://requests.readthedocs.io/) package, which most Python developers know. It is
maintained under [MarketSquare](https://github.com/MarketSquare/robotframework-requests), and
with more than a million downloads a month in late 2026
([PyPI Stats](https://pypistats.org/packages/robotframework-requests)) it is the de facto choice.

Checked in version **0.9.7** (released April 2024; the repository was still updated in 2025):

- **Sessions keep settings together.** `Create Session` sets the base URL, headers, cookies and
  timeouts once; `GET On Session`, `POST On Session` and so on use them. Keywords without a
  session (`GET`, `POST`, ...) exist for one-off requests.
- **Error statuses fail the keyword.** The `... On Session` keywords fail on a `4xx` or `5xx`
  response unless you pass `expected_status`, for example `expected_status=404`. Pass
  `expected_status=any` to check the status yourself.
- **The response is a `requests` object.** Use `${response.status_code}`, `${response.headers}`,
  `${response.text}` and `${response.json()}`, and check them with BuiltIn and Collections
  keywords.
- **Timeouts and cookies have surprises.** They are library-wide, and a request that times out is
  tried again. [Requests and responses](/docs/api_testing/requests_and_responses#timeouts-and-retries) explains both.
- **TLS certificates are not checked by default.** `Create Session` has `verify=False` as its
  default, which also prints an `InsecureRequestWarning`. Pass `verify=${True}`, or the path
  to your company's CA bundle.
- **Everything is logged.** Requests and responses, headers and bodies included, go to the log
  at `INFO` level. That helps debugging, and it means passwords and tokens end up in `log.html`
  unless you take care: [Requests and responses](/docs/api_testing/requests_and_responses#keep-secrets-out-of-the-log)
  shows how.
- **No schema validation.** Checking the shape of a JSON body needs a small keyword of your
  own; [Requests and responses](/docs/api_testing/requests_and_responses#check-the-shape-with-a-schema) shows one.

Choose RequestsLibrary unless you have a reason not to. All examples in this section use it.

## RESTinstance

[RESTinstance](https://github.com/asyrjasalo/RESTinstance) is built for JSON APIs. Instead of
returning a response object, it keeps the last request and response, and you assert on JSON
paths in them:

```robotframework
*** Settings ***
Library    REST    https://restful-booker.herokuapp.com

*** Test Cases ***
Get A Booking With RESTinstance
    GET    /booking
    Integer    response status    200
    Array    response body    minItems=1
```

Checked in version **1.8.0** (released April 2026, Python 3.11 or newer):

- **Assertions are schema keywords.** `Integer`, `String`, `Object`, `Array` and so on check the
  type and constraints of a field, such as `minimum`, `enum` or `pattern`.
- **Schemas come built in.** `Expect Response Body` checks every following response against a
  JSON Schema, and `Output Schema` writes the schema of what the API returned, which is a quick
  start for a schema file.
- **The style is different.** Tests read as a list of checks on "the last response" rather than
  on variables. Some teams like that; others find it harder to combine with their own keywords.

Choose RESTinstance for JSON APIs when schema checks are central and you like its style.

## Browser library

[Browser library](/docs/libraries/browser) is a web testing library, but it can send
API requests too. Two keywords do that, and the difference matters:

- **`Http`** sends the request with the browser's `fetch`, from the open page. It behaves like a
  request of the page itself: the page's cookies are sent, and the browser's CORS rules apply.
- **`Send API Request`** sends the request through the browser context, outside any page. It
  shares the context's cookies, but not the page's rules.

Unlike RequestsLibrary, neither keyword fails on an error status such as `404` by default. Check
the status yourself, or pass `failOnStatusCode=True` to `Send API Request`.

Choose these keywords when a web test needs the API, for example to create test data before the
UI test, or to check through the API what the UI did, all within the same login. For an API suite
on its own, RequestsLibrary is simpler: it needs no browser.

## Spec-driven libraries

When your API has an [OpenAPI](https://www.openapis.org/) description, a library can read it and
generate requests for you. This checks that the API keeps its own contract, and finds edge cases
nobody thought to write a test for.

- **[OpenAPI tools](https://github.com/MarketSquare/robotframework-openapitools)** (2.1.0, June
  2026) contains OpenApiDriver, which generates and runs tests for every endpoint in the
  description, and OpenApiLibCore, keywords you can use in your own tests to build valid requests
  from it.
- **[SchemathesisLibrary](https://github.com/aaltat/robotframework-schemathesis)** (3.1.1,
  December 2026) uses [Schemathesis](https://schemathesis.readthedocs.io/) to generate many test
  cases per endpoint, including unusual input, and checks each response against the description.
  It also works with GraphQL schemas.

These libraries complement hand-written tests rather than replace them: they check that the API
matches its description, but not that it does the right thing for your business. They are only
as good as the description, so they fit best when the description is maintained with the API.

## Other libraries

A few more libraries are useful for specific needs:

- **SOAP web services:** [SOAP Library](https://github.com/MarketSquare/Robot-Framework-SOAP-Library).
- **GraphQL:** a GraphQL request is an HTTP `POST` with the query in a JSON body, so
  RequestsLibrary works fine. Dedicated libraries are listed in awesome-robotframework.
- **Querying JSON with JSONPath:** [JSONLibrary](https://github.com/robotframework-thailand/robotframework-jsonlibrary).
  Note that its last release was in 2022.
- **Replaying a request outside Robot Framework:** [Curlify3](https://github.com/shpaker/curlify3)
  turns RequestsLibrary requests into `curl` commands.

[awesome-robotframework](https://github.com/MarketSquare/awesome-robotframework#messagingcommunication)
lists many more, for HTTP as well as messaging systems such as Kafka, MQTT and JMS.

## Writing your own library

For an API with special needs, such as signed requests, a custom login flow or a binary
protocol, a small [Python library](/docs/extending/custom-libraries/python_library)
of your own can be simpler than bending a generic library. Most teams do this for a handful of
keywords next to RequestsLibrary, not instead of it: the schema keyword in
[Requests and responses](/docs/api_testing/requests_and_responses#check-the-shape-with-a-schema) is an example.

## How to compare them yourself

If you are choosing for a real project, try the candidates against **your own API**, with a
few real test flows. Compare them on:

| Criterion | What to check |
| --- | --- |
| **Your API** | REST with JSON, XML, SOAP, GraphQL, file uploads, streaming? Is there an OpenAPI description? |
| **Authentication** | Can you log in the way your API needs: tokens, OAuth, client certificates, cookies? |
| **Checks** | How do you check a body, a header, a schema? How readable is a failure? |
| **Logs** | Is it clear in `log.html` what was sent and received? Can you keep secrets out? |
| **Maturity** | Release history, number of users, open issues, how quickly bugs get fixed. |
| **Your team** | Which tools and languages does your team already know? |

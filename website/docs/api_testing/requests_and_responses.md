---
sidebar_label: Requests and responses
title: Requests and responses
sidebar_position: 4
---

This page covers what goes into a request (sessions, headers, parameters, bodies and
authentication) and how to check what comes back. The examples use
[RequestsLibrary](choosing_a_library.md#requestslibrary) and
[Restful Booker](https://restful-booker.herokuapp.com/apidoc/index.html).

## Sessions

A session holds everything that is the same for a series of requests: the base URL, headers,
cookies, authentication and timeouts. Create it once, usually in the suite setup, and refer to it
by its alias:

```robotframework
*** Settings ***
Library    RequestsLibrary

Suite Setup       Create Session    booker    https://restful-booker.herokuapp.com
...                   verify=${True}    timeout=10
Suite Teardown    Delete All Sessions
```

- **`verify=${True}`** turns on TLS certificate checks, which are off by default in
  RequestsLibrary. Use the path to a CA bundle instead of `${True}` when your test environment
  uses certificates of your own company.
- **`timeout=10`** makes a request fail after 10 seconds without an answer. Without it, a request
  to a server that hangs waits forever, and so does your pipeline.

Use `Update Session` to change headers or cookies of an existing session, for example after a
login.

:::caution[Timeout and cookies apply to all sessions]
In RequestsLibrary 0.9.7, `timeout=` and `cookies=` of `Create Session` are not stored with the
session: they are library-wide, and the last `Create Session` wins. Cookies given there are sent
with the requests of **every** session, so a login cookie can end up in requests that should be
anonymous.

- Use the same `timeout` for every session, or pass `timeout=` to a single request.
- Add cookies with `Update Session` after `Create Session`. Those are stored with that session only.
:::

## Headers, parameters and bodies

Pass headers, query parameters and bodies as dictionaries:

```robotframework
*** Test Cases ***
Find Bookings By Name
    VAR    &{params}    firstname=Ada    lastname=Lovelace
    ${response}    GET On Session    booker    /booking    params=${params}
    # Sends GET /booking?firstname=Ada&lastname=Lovelace

Create A Booking
    VAR    &{headers}    Accept=application/json
    VAR    &{dates}      checkin=2027-03-01    checkout=2027-03-05
    VAR    &{booking}    firstname=Ada    lastname=Lovelace    totalprice=${420}
    ...                  depositpaid=${True}    bookingdates=${dates}
    ${response}    POST On Session    booker    /booking    json=${booking}    headers=${headers}
```

| Argument | Sends |
| --- | --- |
| `params=` | Query parameters, encoded in the URL. |
| `json=` | A JSON body, with `Content-Type: application/json`. |
| `data=` | A form body (`application/x-www-form-urlencoded`) from a dictionary, or raw text or bytes. |
| `files=` | A `multipart/form-data` upload. |
| `headers=` | Extra headers for this request, on top of the session's headers. |

Mind the types in a JSON body. `totalprice=420` sends the text `"420"`; `totalprice=${420}` sends
the number `420`. The same goes for `${True}`, `${False}` and `${None}`, which become `true`,
`false` and `null`.

## Authentication

APIs log you in in different ways. The common ones are below; the snippets read `${API_URL}`,
`${API_USER}` and `${API_PASSWORD}` from variables you set for your environment, as
[Suite design](suite_design.mdx#settings-per-environment) describes.

**Basic authentication:** give the session a username and password.

```robotframework
VAR    @{auth}    ${API_USER}    ${API_PASSWORD}
Create Session    admin    ${API_URL}    auth=${auth}    verify=${True}
```

**A token in a header:** log in once, then add the token to the session.

```robotframework
${response}    POST On Session    api    /login    json=${credentials}
VAR    &{headers}    Authorization=Bearer ${response.json()}[access_token]
Update Session    api    headers=${headers}
```

**A token in a cookie:** the same, with `Update Session    api    cookies=${cookies}`. Restful
Booker works this way; the [Suite design](suite_design.mdx) example shows the whole login keyword.

Log in once per suite, in the suite setup, not before every test. It is faster, and many APIs
limit how often you can log in. If tokens expire during a long run, the login keyword is the one
place to handle that.

:::tip[Check that the login worked]
Restful Booker answers a wrong password with `200 OK` and the body
`{"reason": "Bad credentials"}`. A login keyword that only checks the status would carry on
without a token, and every later test would fail with a confusing `403`. Check that the token is
there, and fail the login keyword with a clear message if it isn't.
:::

## Keep secrets out of the log

Robot Framework logs the value of every variable it sets, and RequestsLibrary logs the headers
and body of every request and response. A password or token used in a test ends up in
`output.xml` and `log.html`, which are often kept as CI artifacts and shared widely.

- **Don't put real credentials in `.robot` files.** Read them from environment variables, with
  `%{API_PASSWORD}`, or pass them on the command line with `--variable`. In CI, use the secret
  store of your CI system.
- **Mark passwords as secret.** Since Robot Framework 7.4, a variable of type `Secret` is logged
  as `<secret>`. Secrets can't be written in the test data; they come from an environment
  variable or the command line:

  ```robotframework
  *** Variables ***
  ${API_PASSWORD: Secret}    %{API_PASSWORD}
  ```

  A library gets the real value through `${API_PASSWORD.value}`, and RequestsLibrary logs what it
  sends, so the login request needs the next step too.
- **Turn logging off around the login.** Set the log level to `NONE` for the login, and reset it
  in the keyword's teardown, so it is reset even when the login fails:

  ```robotframework
  *** Keywords ***
  Log In
      Set Log Level    NONE
      VAR    &{credentials}    username=${API_USER}    password=${API_PASSWORD.value}
      ${response}    POST On Session    api    /login    json=${credentials}
      Should Not Be Empty    ${response.json()}[access_token]    msg=Login failed: no token
      VAR    &{headers}    Authorization=Bearer ${response.json()}[access_token]
      Update Session    api    headers=${headers}
      [Teardown]    Reset Log Level
  ```

  Keep the failure message free of the response, which may contain the token.

- **Tokens still show up** in the headers of later requests. Use short-lived tokens for test
  accounts that can only reach test data, and treat logs from runs against shared environments
  as sensitive.

## Check the status

The `... On Session` keywords fail on any `4xx` or `5xx` response. That makes errors visible
without extra code, and gives you three ways to check the status:

```robotframework
# Any success status passes; an error status fails the keyword.
GET On Session    booker    /booking/${id}

# Exactly this status passes; anything else fails.
GET On Session    booker    /booking/${id}    expected_status=404

# The keyword doesn't check; you do.
${response}    GET On Session    booker    /booking/${id}    expected_status=any
Status Should Be    404    ${response}
```

Be explicit when the exact status matters, such as `201` after creating something, or `404`
after deleting it. `expected_status=any` is for when the test needs to look at the response
before deciding.

## Check the body

The status says the server answered; the body says whether it answered correctly. Get the body
with `${response.json()}` and check the fields that matter for the test:

```robotframework
VAR    ${booking}    ${response.json()}
Should Be Equal    ${booking}[lastname]    Lovelace
Should Be Equal As Integers    ${booking}[totalprice]    420
Should Be Equal    ${booking}[bookingdates][checkin]    2027-03-01
```

A few habits make these checks better:

- **Check what the test is about.** A test for changing the price checks the price. Checking
  every field in every test makes tests break for reasons unrelated to what they test.
- **Compare part of a dictionary** with `Dictionary Should Contain Sub Dictionary` from
  [Collections](https://robotframework.org/robotframework/latest/libraries/Collections.html), when
  several fields matter and the rest doesn't.
- **Compare with the right types.** JSON numbers become Python numbers. Use
  `Should Be Equal As Integers` or `Should Be Equal As Numbers`, or compare with `${420}`.
- **Don't compare generated values** such as ids and timestamps with fixed values. Check that they
  are there and have the right form instead.
- **Check headers when they are part of the contract,** such as `Content-Type`, `Location` after
  a create, or caching headers: `${response.headers}[Content-Type]`.

## Check the shape with a schema

Field checks tell you that the values are right. A [JSON Schema](https://json-schema.org/) tells
you that the **shape** is right: which fields must be there, and what type each one has. One schema
check per response catches a renamed field, a number that became a string, or a field that went
missing, in every test that reads that response.

A schema for a Restful Booker booking:

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "type": "object",
  "required": ["firstname", "lastname", "totalprice", "depositpaid", "bookingdates"],
  "properties": {
    "firstname": {"type": "string"},
    "lastname": {"type": "string"},
    "totalprice": {"type": "integer"},
    "depositpaid": {"type": "boolean"},
    "bookingdates": {
      "type": "object",
      "required": ["checkin", "checkout"],
      "properties": {
        "checkin": {"type": "string", "format": "date"},
        "checkout": {"type": "string", "format": "date"}
      }
    },
    "additionalneeds": {"type": "string"}
  }
}
```

RequestsLibrary has no schema keyword, but a small Python library adds one on top of the
[jsonschema](https://python-jsonschema.readthedocs.io/) package (`pip install jsonschema`). It
reports every problem at once, instead of only the first. Each method marked with `@keyword` becomes
a keyword: `validate_json` is used as `Validate Json`.

```python title="libraries/JsonSchema.py"
import json
from pathlib import Path

from jsonschema import Draft202012Validator
from robot.api.deco import keyword, library


@library(scope="GLOBAL")
class JsonSchema:
    def __init__(self):
        self._schemas = {}

    @keyword
    def validate_json(self, data, schema_path: Path):
        """Fails with every schema error in ``data``, not only the first one."""
        validator = self._validator(schema_path)
        errors = sorted(validator.iter_errors(data), key=lambda e: list(e.path))
        if errors:
            details = "\n".join(
                f"- {'/'.join(map(str, e.path)) or '(root)'}: {e.message}" for e in errors
            )
            raise AssertionError(f"JSON does not match {schema_path.name}:\n{details}")

    def _validator(self, schema_path: Path):
        if schema_path not in self._schemas:
            schema = json.loads(schema_path.read_text(encoding="utf-8"))
            Draft202012Validator.check_schema(schema)
            self._schemas[schema_path] = Draft202012Validator(
                schema, format_checker=Draft202012Validator.FORMAT_CHECKER
            )
        return self._schemas[schema_path]
```

```robotframework
*** Settings ***
Library    libraries/JsonSchema.py

*** Keywords ***
Get Booking
    [Arguments]    ${id}
    ${response}    GET On Session    booker    /booking/${id}
    Validate Json    ${response.json()}    ${CURDIR}/schemas/booking.json
    RETURN    ${response.json()}
```

A response with the wrong shape fails with a list of what's wrong:

```text
JSON does not match booking.json:
- (root): 'lastname' is a required property
- firstname: 1 is not of type 'string'
- totalprice: 'abc' is not of type 'integer'
```

Two details in the library matter. `check_schema` fails straight away on a schema with a mistake in
it, instead of in the middle of a test. And `format_checker` makes formats such as `"format": "date"`
count: without it, the `jsonschema` package treats a format as a note, and `"2027-13-45"` would pass
as a date.

Put the schema check in the keyword that calls the endpoint, as above, so every test that uses the
endpoint checks the shape without thinking about it. If the API has an OpenAPI description, the
schemas are already in it; the [spec-driven libraries](choosing_a_library.md#spec-driven-libraries)
use them directly.

Download the library and schema from [here](/code-examples/api_testing/libraries/JsonSchema.py)
and [here](/code-examples/api_testing/schemas/booking.json).

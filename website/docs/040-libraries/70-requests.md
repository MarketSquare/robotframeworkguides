---
sidebar_label: Requests Library
title: Requests Library
description: Test HTTP APIs from Robot Framework with RequestsLibrary, a wrapper around the Python Requests library.
tags: [libraries, api-testing]
content_type: how-to
status: current
applicable_versions: version-independent
---

:::note[Before you start]
This page assumes Robot Framework is installed. See [Install](/docs/start-here/install).
:::

Choose ``RequestsLibrary`` when you are testing HTTP APIs (REST or similar) rather than a browser UI. It is a [Robot Framework](https://robotframework.org/) library
aimed to provide HTTP api testing functionalities by wrapping the well known [Python Requests Library](https://github.com/kennethreitz/requests).

See [Keyword Documentation](https://marketsquare.github.io/robotframework-requests/doc/RequestsLibrary.html) for available keywords and more information about the library in general.

## Install stable version
```sh
pip install robotframework-requests
```

## 🤖 Quick start
```robotframework
*** Settings ***
Library               RequestsLibrary

*** Test Cases ***

Quick Get Request Test
    ${response}=    GET  https://www.google.com

Quick Get Request With Parameters Test
    ${response}=    GET  https://www.google.com/search  params=query=ciao  expected_status=200

Quick Get A JSON Body Test
    ${response}=    GET  https://jsonplaceholder.typicode.com/posts/1
    Should Be Equal As Strings    1  ${response.json()}[id]
```

See examples for [Restful Booker](/docs/examples/restfulbooker)

## Learn more

The [API Testing](/docs/api_testing/overview) section shows how to use RequestsLibrary in a real
suite: sessions, authentication, checking responses with a schema, test data and parallel runs.

---
sidebar_label: Create Non-Python Libraries
title: Non-Python Libraries
description: How to expose a library written in another language, such as Rust via PyO3, as a Robot Framework library.
tags: [extending, custom-libraries]
content_type: how-to
status: current
applicable_versions: version-independent
---

This page is for developers whose keyword logic already lives in a non-Python language and who want to expose it to Robot Framework - for example an existing Rust codebase - rather than reimplementing it in Python. It shows one worked example (Rust via PyO3, built as a Python extension module) that illustrates the general pattern: as long as your language can be wrapped into an importable Python module, Robot Framework can use it like any other library. For a pure-Python library, see [Python Libraries](/docs/extending/custom-libraries/python_library).

:::note[Before you start]
This page assumes you are comfortable building Python extension modules from another language (Rust and PyO3 in this example) and have a Robot Framework suite to use the library from. See [Install](/docs/start-here/install).
:::

### Rust

Create a dynamic system library (crate_type = "cdylib") from the following source code.

:::info[PyO3 version]
This example targets **PyO3 0.29** and uses its `Bound` API. The older "GIL Refs" API - module functions taking `_py: Python` and `m: &PyModule` - was deprecated in PyO3 0.21 and **removed in PyO3 0.23**, so snippets written against it no longer compile with current PyO3.
:::

```rust
#![allow(non_snake_case)]

use std::collections::HashMap;

use pyo3::prelude::*;

#[pyfunction]
fn sum_as_string(a: i32, b: i32) -> PyResult<String> {
    Ok((a + b).to_string())
}

#[pyfunction]
fn join_strings(a: Vec<String>) -> PyResult<String> {
    Ok(a.join(","))
}

#[pyfunction]
fn sum_values(a: HashMap<String, i32>) -> PyResult<i32> {
    let mut values_sum = 0;
    for (_key, value) in &a {
        values_sum += value;
    }
    Ok(values_sum)
}

#[pymodule]
fn RustyLibrary(m: &Bound<'_, PyModule>) -> PyResult<()> {
    m.add_function(wrap_pyfunction!(sum_as_string, m)?)?;
    m.add_function(wrap_pyfunction!(join_strings, m)?)?;
    m.add_function(wrap_pyfunction!(sum_values, m)?)?;
    Ok(())
}
```

The library can then be used as follows.

```robotframework
*** Settings ***
Library    RustyLibrary

*** Test Cases ***
Integer Argument Conversion Test
    ${x} =    Sum As String    ${5}    ${20}
    Should Be Equal    ${x}    25

List Argument Conversion Test
    @{MY_LIST} =    Create List    spam    eggs

    ${y} =    Join Strings    ${MY_LIST}
    Should Be Equal    ${y}    spam,eggs

Dictionary Argument Conversion Test
    &{MY_DICT} =    Create Dictionary    spam    ${11}    eggs    ${22}

    ${z} =    Sum Values    ${MY_DICT}
    Should Be Equal    ${z}    ${33}
```

A complete working example that includes all build files (e.g. Cargo.toml) can be found on [GitHub / mneiferbag / robot-python-test-library](https://github.com/mneiferbag/robot-rust-test-library). Note that this reference repository pins an older PyO3 release and therefore still uses the GIL Refs signature shown in the PyO3 version note above.

## Where to go next

- [Python Libraries](/docs/extending/custom-libraries/python_library) for the pure-Python equivalent of what this Rust example does.
- [Package and release your own libraries](/docs/extending/custom-libraries/releasing_your_own_libraries) once your library is ready to distribute.
- The Robot Framework User Guide's [Creating test libraries](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html#creating-test-libraries) chapter for the underlying API.
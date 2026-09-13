---
title: Extending Robot Framework
description: A map of the ways to extend Robot Framework - listeners, pre-run modifiers, and the Robot Framework API - so you can pick the right mechanism for your problem.
tags: [extending, listeners, rf-api]
content_type: explanation
status: current
applicable_versions: version-independent
---

# Overview

This page is for anyone who has decided the built-in keywords and reporting aren't enough - you want to react to test execution, change what runs before it starts, or drive Robot Framework from your own Python code. It gives a quick map of the three main extension points and links to the dedicated page for each, so you can pick the one that matches your problem instead of reading all three pages up front.

## Listeners

Listeners can *watch* the execution of the test suite and perform actions based on the events that are triggered during the execution.
Listeners can be enabled by using the `--listener` option when running the test suite.  

Example events on which the listener can react on are:

- start/end of a test suite
- start/end of a test case
- start/end of a keyword
- ...

Check out the [Listener Chapter](/docs/extending/listeners) for more information.

## PreRunModifier

A PreRunModifier can modify the test suite before it is actually executed.  
It is like a "dry run" of the test suite with the possibility to modify the test suite before the actual execution.
It can be enabled by using the `--prerunmodifier` option when running the test suite.

Check out the [PreRunModifier Chapter](/docs/extending/prerunmodifier) for more information.

## Robot Framework API

The Robot Framework API allows us to  

- Run commands like `robot` and `rebot` from Python scripts
- Access and modify all kinds of Robot Framework objects before, during and after the execution of the test suite

Check out the [Robot Framework API Chapter](/docs/extending/rf-api) for more information.

## Where to go next

- [Custom libraries](/docs/extending/custom-libraries/python_library) if you need new keywords rather than a hook into execution.
- [Parsing test results](/docs/extending/parsing-results) if you want to process an existing `output.xml` after a run instead of reacting during it.
- The Robot Framework User Guide's [Extending Robot Framework](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html#extending-robot-framework) chapter for the complete API reference.


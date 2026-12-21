---
title: Robot Framework API
description: How to run Robot Framework from Python and access or modify execution results and other Robot Framework objects through its public API.
tags: [extending, rf-api]
content_type: how-to
status: current
applicable_versions: version-independent
---

# Robot Framework API

This page is for anyone who wants to drive Robot Framework programmatically from Python - running suites without shelling out to the `robot` command, or reading/writing execution results and other Robot Framework objects in a script or tool. If you instead want to hook into a *live* test run (react while it executes) or change test data *before* a run, see [Listeners](/docs/extending/listeners) and [PreRunModifier](/docs/extending/prerunmodifier) - those build on parts of this same API.

## What is the Robot Framework API?

The Robot Framework API allows us to do two main things.  

- Run commands like `robot` and `rebot` from Python scripts
- Access and modify all kinds of Robot Framework objects, e.g.
    - Execution Results
    - Test Suites
    - Parsers
    - Logger
    - Result Writer
    - ...

Check out the [Public API](https://robot-framework.readthedocs.io/en/master/index.html#module-robot.api) and [Entry Points](https://robot-framework.readthedocs.io/en/master/index.html#entry-points) for more information.

:::note[Before you start]
This page assumes you are comfortable writing Python and have Robot Framework installed. See [Install](/docs/start-here/install).
:::

You can use the API to build your own tools or integrate Robot Framework with other tools.  
Examples are

- Integrating Robot Framework with (Test Management) Tools like Jira or TestRail
- Building your own Test Runner in Python
- Create tools for analyzing and refactoring Robot Framework Tests (like `robotidy` or `robocop`)
- Create UIs for Robot Framework
- Create Tools to distribute Robot Framework Tests
- Create Web Services for Robot Framework
- ...

Use your imagination 🦄

## Run Robot Framework from Python

Usually, we run Robot Framework from the command line.

```bash	
robot tests.robot
```

We often pass some arguments to the command, like `--variable` or `--outputdir`.

```bash
robot --variable BROWSER:chrome --outputdir results tests.robot
```

But we can also run Robot Framework from Python scripts.

```python
from robot import run

run('tests.robot', variable=['BROWSER:chrome'], outputdir='results')
```

The `run` function takes the same arguments as the `robot` command.

Check out the command-line options in the [Robot Framework User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html#command-line-options) for more information.  

The only difference when using the `run` function is

- we don't need to prefix the arguments with `--`
    - e.g. `--variable` becomes `variable`
- boolean arguments like `--dryrun` or `--exitonfailure` need to be set to `True` (or `False`)
    - e.g. `--dryrun` becomes `dryrun=True`
- options which can be specified multiple times (like `--variable`) need to be passed as a list
    - e.g. `--variable BROWSER:chrome --variable URL:https://www.google.com` becomes `variable=['BROWSER:chrome', 'URL:https://www.google.com']`

If you prefer the command line syntax, you can use the `robot.run_cli` function.

```python
from robot import run_cli

rc = run_cli(['--variable', 'BROWSER:chrome', '--outputdir', 'results', 'tests.robot'], exit=False)
```

:::caution[`run_cli` exits the process by default]
`run_cli` has `exit=True` as its default and calls `sys.exit()` with the return code, so `rc` is never assigned and nothing after that line in your script runs. Pass `exit=False` whenever you want to keep going, as in the example above.
:::

## Access and Modify Robot Framework Objects

### Execution Results

#### Access Execution Results after a Test Run

After a test run, we can access the execution results with the `ExecutionResult` object.

The `ExecutionResult` object is created from an `output.xml` file.

:::caution[`run` does not return results]
`robot.run` and `robot.run_cli` return the **return code** as an `int` (`0` when all tests passed, otherwise the number of failed tests, up to 250), not an `ExecutionResult`. To get at the results, read the `output.xml` the run produced with `ExecutionResult`, or use [`robot.running.TestSuite.run`](#access-execution-results-returned-by-testsuiterun), which really does return a result object.
:::

##### Print the number of passed and failed tests

The example below shows how to print the number of passed and failed tests.

```python
from robot.api import ExecutionResult
result = ExecutionResult('output.xml')
stats = result.statistics
print(f"Number of Failed Tests: {stats.total.failed}")
print(f"Total number of Tests: {stats.total.total}")
```	

The counts live on `stats.total`, not on `stats` itself - `stats.failed` raises `AttributeError: 'Statistics' object has no attribute 'failed'`.

##### Write the test name and status to a markdown file

You can combine the `ExecutionResult` object with the [ResultVisitor](https://robot-framework.readthedocs.io/en/stable/autodoc/robot.result.html?highlight=Resultvisitor%20#module-robot.result.visitor) class to access the results in a structured way.  

The `ResultVisitor` class will allow you to "walk" through the results and react to certain events (similar to the [Listener](/docs/extending/listeners))

The example below will visit all tests and write the test name and status to a markdown file.

```python title="report.py"
from robot.api import ExecutionResult, ResultVisitor
import sys

class MyResultVisitor(ResultVisitor):
    def __init__(self, markdown_file='report.md'):
        self.failed_tests = []
        self.passed_tests = []
        self.markdown_file = markdown_file

    def visit_test(self, test):
        if test.status == 'FAIL':
            self.failed_tests.append(test.name)
        elif test.status == 'PASS':
            self.passed_tests.append(test.name)

    def end_result(self, result):
        # Create a new markdown file
        with open(self.markdown_file, "w") as f:
            f.write("# Robot Framework Report\n")
            f.write("|Test|Status|\n")
            f.write("|---|---|\n")
            for test in self.passed_tests:
                f.write(f"|{test}|PASS|\n")
            for test in self.failed_tests:
                f.write(f"|{test}|FAIL|\n")
                
if __name__ == '__main__':
    try:
        output_file = sys.argv[1]
    except IndexError:
        output_file = "output.xml"
    try:
        markdown_file = sys.argv[2]
    except IndexError:
        markdown_file = "report.md"
    result = ExecutionResult(output_file)
    result.visit(MyResultVisitor())
```

```bash	
python report.py output.xml report.md
```

That's how the result will look like:

###### Robot Framework Report
|Test|Status|
|---|---|
|My First Test Case|PASS|
|My Second Test Case As Keyword|PASS|
|Some Other Test Case|PASS|
|A Failed Test Case|FAIL|

####  Access Execution Results after a run started with the `run` function

The `run` function returns the **return code** as an `int`, not a result object. To look at the results of the run it just finished, read the `output.xml` it wrote from the `outputdir` you passed in.

```python
from robot import run
from robot.api import ExecutionResult

rc = run('tests.robot', variable=['BROWSER:chrome'], outputdir='results')
print(f"Return code: {rc}")

result = ExecutionResult('results/output.xml')
print(result.suite.name)
stats = result.statistics
print(f"Number of Failed Tests: {stats.total.failed}")
print(f"Total number of Tests: {stats.total.total}")
```

#### Access Execution Results returned by `TestSuite.run`

If you would rather get a result object straight back, build the suite yourself with `robot.running.TestSuite` and run it. Its `run` method returns a [`Result`](https://robot-framework.readthedocs.io/en/stable/autodoc/robot.result.html#robot.result.executionresult.Result) object, so no `output.xml` round trip is needed.

```python
from robot.running import TestSuite

suite = TestSuite.from_file_system('tests.robot')
result = suite.run(variable=['BROWSER:chrome'], outputdir='results')

print(result.suite.name)
stats = result.statistics
print(f"Number of Failed Tests: {stats.total.failed}")
print(f"Total number of Tests: {stats.total.total}")
```

## Where to go next

- [Listeners](/docs/extending/listeners) to react to events while a suite is executing, instead of after it via `ExecutionResult`.
- [PreRunModifier](/docs/extending/prerunmodifier) to change test data before execution using the same visitor pattern shown here.
- [Parsing test results](/docs/extending/parsing-results) for more on reading an existing `output.xml`.
- The Robot Framework User Guide's [Extending Robot Framework](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html#extending-robot-framework) chapter, and the [Public API](https://robot-framework.readthedocs.io/en/master/index.html#module-robot.api) reference, for the complete API surface.
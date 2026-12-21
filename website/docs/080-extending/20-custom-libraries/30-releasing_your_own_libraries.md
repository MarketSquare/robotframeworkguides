---
sidebar_label: Create And Release Libraries
title: Package and Release Your Own Libraries
description: Package a Robot Framework library with pyproject.toml and hatchling, build it with uv build, and publish it to PyPI using Trusted Publishing from GitHub Actions.
tags: [extending, custom-libraries, packaging]
content_type: how-to
status: current
applicable_versions: "verified with uv 0.11.15, hatchling, Python 3.13, Robot Framework 7.4.2"
---

This page is for anyone who has written a Robot Framework library — for testing, RPA, or any other automation — and wants to hand it to other people as an installable package instead of a folder they copy around. It walks through writing a `pyproject.toml` with hatchling, shipping `.resource` files inside the distribution, keeping a single source of truth for the version, building with `uv build`, checking the artifacts, and publishing to PyPI without storing an API token anywhere. It also collects three RoboCon conference talks (2021-2022) on the same subject; because they predate current `pyproject.toml`-based packaging practice, treat their packaging and publishing steps as historical context and the walkthrough below as the current how-to.

Check out the [Robot Framework User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html#extending-robot-framework) for more information.

:::note[Before you start]
You need a working library — see [Python Libraries](/docs/extending/custom-libraries/python_library) for writing the keywords themselves — and [uv](https://docs.astral.sh/uv/) installed. See [Dependency Management](/docs/building-a-project/dependency-management) for how uv fits into a Robot Framework project.
:::

## Do you need a package at all?

Most Robot Framework projects should **not** be packaged. A suite of `.robot` files with a `resources/` folder next to it is an application you run, not a library you distribute — keep it in the repository and import it by path.

Package your library when one of these is true:

- Several repositories need the same keywords, and copying the files between them has become a maintenance problem.
- People outside your team should be able to `pip install`/`uv add` it.
- You want the keywords versioned and resolvable like any other dependency, so a lockfile can pin them.

If none of that applies, a `.resource` file in the repository is the simpler answer, and it stays the simpler answer for a long time.

## Project layout

The walkthrough below uses this layout, with the code under `src/`:

```text
robotframework-examplelibrary/
├── LICENSE
├── README.md
├── pyproject.toml
└── src/
    └── ExampleLibrary/
        ├── __init__.py
        └── resources/
            └── example.resource
```

The library itself is an ordinary Robot Framework library class:

```python
"""Example Robot Framework library used to demonstrate packaging."""

from robot.api.deco import keyword, library

__version__ = "0.1.0"


@library(scope="GLOBAL", version=__version__)
class ExampleLibrary:
    """Example library with a couple of keywords."""

    ROBOT_LIBRARY_SCOPE = "GLOBAL"
    ROBOT_LIBRARY_VERSION = __version__

    @keyword
    def add_numbers(self, first: int, second: int) -> int:
        """Return the sum of ``first`` and ``second``."""
        return first + second

    @keyword
    def shout(self, text: str) -> str:
        """Return ``text`` in upper case with an exclamation mark."""
        return f"{text.upper()}!"
```

## The pyproject.toml

One file describes both how the package is built and what it contains:

```toml
[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

[project]
name = "robotframework-examplelibrary"
dynamic = ["version"]
description = "An example Robot Framework library"
readme = "README.md"
requires-python = ">=3.9"
license = "MIT"
license-files = ["LICENSE"]
authors = [{ name = "Your Name", email = "you@example.com" }]
keywords = ["robotframework", "testing", "rpa", "automation"]
dependencies = ["robotframework>=6.0"]
classifiers = [
    "Framework :: Robot Framework",
    "Framework :: Robot Framework :: Library",
    "Programming Language :: Python :: 3",
    "Topic :: Software Development :: Testing",
]

[project.urls]
Homepage = "https://github.com/your-org/robotframework-examplelibrary"

[tool.hatch.version]
path = "src/ExampleLibrary/__init__.py"

[tool.hatch.build.targets.wheel]
packages = ["src/ExampleLibrary"]
```

A few things worth spelling out:

- **`[build-system]`** names the build backend. [Hatchling](https://hatch.pypa.io/latest/config/build/) is the recommendation here: it needs no configuration in the simple case, and it handles the two things Robot Framework libraries almost always need — non-Python payload and a version read from the code — without plugins or workarounds.
- **`dependencies`** must list `robotframework` itself. Your library is useless without it, and pinning a floor (`>=6.0`) tells the resolver what you actually support.
- **`requires-python`** should match the oldest Python you test against, not the one you happen to develop on.
- **`classifiers`** are free-text-but-not-really: only values from the [official classifier list](https://pypi.org/classifiers/) are accepted. `Framework :: Robot Framework` and `Framework :: Robot Framework :: Library` are the ones that make your package findable as a Robot Framework library.
- **`license` and `license-files`** use the modern [PEP 639](https://peps.python.org/pep-0639/) form: an SPDX expression plus the files to ship. The license file ends up in the wheel's `.dist-info/licenses/` directory.

See the [Python Packaging User Guide](https://packaging.python.org/en/latest/guides/writing-pyproject-toml/) for the full list of `[project]` fields.

### Naming: the robotframework- prefix

By convention, Robot Framework libraries on PyPI are named `robotframework-<something>` — `robotframework-browser`, `robotframework-requests`, `robotframework-appiumlibrary`. The distribution name is what people type to install it; the import name is the Python package inside, and the two do not have to match. `robotframework-examplelibrary` above installs a package imported as `ExampleLibrary`, which is exactly how the established libraries do it.

:::tip[Check the name is free first]
Distribution names are claimed on a first-come basis and cannot be reused after a release. Look the name up on [PyPI](https://pypi.org/) before you write it into `pyproject.toml`.
:::

### How hatchling finds your package

With a `src/` layout, tell hatchling which directory is the package:

```toml
[tool.hatch.build.targets.wheel]
packages = ["src/ExampleLibrary"]
```

The `src/` prefix is stripped in the wheel, so the installed package is importable as `ExampleLibrary`. Without this table, hatchling guesses from the project name — and `robotframework-examplelibrary` does not map to a directory called `ExampleLibrary`, so the guess fails. Naming it explicitly is one line and removes the guesswork.

## One source of truth for the version

Robot Framework libraries carry their own version in `ROBOT_LIBRARY_VERSION`, which is what `libdoc` and the log report. That number must not drift from the one on PyPI, so do not write it twice. Keep `__version__` in the code and have hatchling read it:

```toml
[project]
dynamic = ["version"]

[tool.hatch.version]
path = "src/ExampleLibrary/__init__.py"
```

`dynamic = ["version"]` says "the backend supplies this", and [`[tool.hatch.version]`](https://hatch.pypa.io/latest/version/) points at the file holding `__version__`. In the library class, `ROBOT_LIBRARY_VERSION = __version__` reuses the same variable. Now one edit — `__version__ = "0.2.0"` — changes the built artifacts *and* what `libdoc` prints, with nothing to keep in sync by hand.

## Build the distributions

```bash
uv build
```

```text
Building source distribution...
Building wheel from source distribution...
Successfully built dist/robotframework_examplelibrary-0.1.0.tar.gz
Successfully built dist/robotframework_examplelibrary-0.1.0-py3-none-any.whl
```

Two artifacts land in `dist/`:

- The **sdist** (`.tar.gz`) is the source: your code plus `pyproject.toml`, `README.md` and `LICENSE`. It is what someone builds from if they cannot use the wheel.
- The **wheel** (`.whl`) is the installable, pre-built form. `py3-none-any` means pure Python, any Python 3, any platform — which is what a Robot Framework library normally is.

Note the order in the output: `uv build` builds the sdist first and then builds the wheel *from that sdist*. That is a useful property — if a file is missing from the sdist, the wheel build notices instead of silently succeeding from your working directory.

## Shipping .resource and other non-Python files

This is the part that catches Robot Framework authors out. A library often ships `.resource` or `.robot` files, JSON schemas or other data, and those are not Python modules — so nothing includes them automatically just because they are in the repository.

The `example.resource` from the layout above builds a higher-level keyword on top of the library's own keywords:

```robotframework title="src/ExampleLibrary/resources/example.resource"
*** Settings ***
Library    ExampleLibrary

*** Keywords ***
Greet Loudly
    [Arguments]    ${name}
    ${greeting}=    Shout    Hello ${name}
    RETURN    ${greeting}
```

The rule with hatchling is simple: **files inside the package directory are included; files outside it are not.** Put `example.resource` in `src/ExampleLibrary/resources/` and it ships. Put it in a top-level `resources/` folder next to `pyproject.toml` and it does not, no matter that it sits in the same repository.

Verify it rather than trusting it — look inside the wheel, which is just a zip:

```bash
unzip -l dist/robotframework_examplelibrary-0.1.0-py3-none-any.whl
```

```text
  Length      Date    Time    Name
---------  ---------- -----   ----
      654  02-02-2020 00:00   ExampleLibrary/__init__.py
      170  02-02-2020 00:00   ExampleLibrary/resources/example.resource
      681  02-02-2020 00:00   robotframework_examplelibrary-0.1.0.dist-info/METADATA
       87  02-02-2020 00:00   robotframework_examplelibrary-0.1.0.dist-info/WHEEL
       12  02-02-2020 00:00   robotframework_examplelibrary-0.1.0.dist-info/licenses/LICENSE
      567  02-02-2020 00:00   robotframework_examplelibrary-0.1.0.dist-info/RECORD
```

The `.resource` file is there. Do the same for the sdist with `tar tzf dist/*.tar.gz`.

:::tip[Your users can import the resource by package path]
Robot Framework resolves a non-absolute `Resource` path against the module search path as well as the importing file's directory. So once the package is installed, a suite anywhere on disk can write:

```robotframework
*** Settings ***
Resource    ExampleLibrary/resources/example.resource
```

No `${CURDIR}` gymnastics and no absolute path in the suite.
:::

## Check the artifacts before you release

A release cannot be taken back — PyPI does not allow re-uploading a version, even a deleted one. Two cheap checks before you publish:

**Validate the metadata.** `twine check` parses the artifacts the way PyPI will, and catches a malformed README (which would otherwise render as a wall of raw text on your project page):

```bash
uv tool run twine check dist/*
```

```text
Checking dist/robotframework_examplelibrary-0.1.0-py3-none-any.whl: PASSED
Checking dist/robotframework_examplelibrary-0.1.0.tar.gz: PASSED
```

`uv tool run` fetches twine into a throwaway environment, so it does not become a dependency of your project.

**Install the wheel somewhere clean and actually use it.** Metadata being valid says nothing about the keywords working:

```bash
uv venv /tmp/check
VIRTUAL_ENV=/tmp/check uv pip install dist/*.whl
```

Then run a small suite against the installed package — not against your working copy:

```robotframework
*** Settings ***
Library     ExampleLibrary
Resource    ExampleLibrary/resources/example.resource

*** Test Cases ***
Keywords From The Installed Package Work
    ${sum}=     Add Numbers    2    3
    Should Be Equal As Integers    ${sum}    5
    ${loud}=    Greet Loudly    World
    Should Be Equal    ${loud}    HELLO WORLD!
```

`libdoc` is a second, faster check — it imports the library the same way Robot Framework does and reports the version, which is a direct test of the single-source-of-truth setup above:

```bash
python -m robot.libdoc ExampleLibrary list
python -m robot.libdoc ExampleLibrary version
```

## Publish

### Recommended: Trusted Publishing from GitHub Actions

[Trusted Publishing](https://docs.pypi.org/trusted-publishers/) lets PyPI accept an upload from a specific GitHub Actions workflow in a specific repository, authenticated by a short-lived [OpenID Connect](https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/about-security-hardening-with-openid-connect) token that GitHub mints for that one job. There is no API token to create, store as a secret, rotate, or leak — which is the whole point.

Set it up once in your PyPI project settings under *Publishing*, following [Adding a trusted publisher](https://docs.pypi.org/trusted-publishers/adding-a-publisher/): you name the GitHub owner, repository, workflow filename, and optionally an environment. For a project that does not exist on PyPI yet, PyPI supports a *pending* publisher so the first release can also come from CI.

Then the workflow, based on the example in the official [`pypa/gh-action-pypi-publish`](https://github.com/pypa/gh-action-pypi-publish) README:

```yaml
# .github/workflows/publish.yml
name: Publish to PyPI

on:
  push:
    tags:
      - "v*"

jobs:
  build:
    name: Build distributions
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: astral-sh/setup-uv@v10
      - name: Build sdist and wheel
        run: uv build
      - uses: actions/upload-artifact@v7
        with:
          name: dist
          path: dist/

  publish:
    name: Upload release to PyPI
    needs: build
    runs-on: ubuntu-latest
    environment:
      name: pypi
      url: https://pypi.org/p/robotframework-examplelibrary
    permissions:
      id-token: write # mandatory for trusted publishing
    steps:
      - uses: actions/download-artifact@v8
        with:
          name: dist
          path: dist/
      - name: Publish package distributions to PyPI
        uses: pypa/gh-action-pypi-publish@v1.14.2
```

Three details are load-bearing:

- **`permissions: id-token: write`** is what allows the job to request the OIDC token PyPI verifies. Without it the upload fails. Grant it on the publishing job only, never at workflow level — any step in a job that has it can request a token.
- **Building and publishing are separate jobs.** The publishing job checks out nothing and runs no project code; it only downloads the artifacts and uploads them. A malicious dependency pulled in during the build therefore never runs in the job that holds the token.
- **No `username` or `password`.** Supplying either takes the action out of the trusted-publishing flow.

Pin the action to a tag (`@v1.14.2` above) rather than following `release/v1`, so a new release of the action cannot change what runs in the job that holds your publishing rights.

### From your machine

If you are not publishing from CI, upload the contents of `dist/` directly:

```bash
uv publish
```

This needs a PyPI API token (`uv publish --token ...`, or `UV_PUBLISH_TOKEN` in the environment). It is the right tool for a one-off or a private index, but for a project on PyPI prefer the workflow above: a long-lived token on a laptop is exactly the credential Trusted Publishing exists to eliminate.

## Conference talks

The three RoboCon talks below cover the same ground from a presenter's perspective. They remain useful for the *why* and for seeing a library grow end to end; their packaging mechanics predate the `pyproject.toml` workflow described above.

## Creating Python Keywords and Libraries

Talk **Creating Libraries - Why and How** from RoboCon 2021  
<iframe width="560" height="315" src="https://www.youtube.com/embed/DxqCP_EJJXc" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen></iframe>

## Releasing your own Library

Talk **“For the very first time” - Start to Code, Test, Package & Publish your first Library** from RoboCon 2022  
<iframe width="560" height="315" src="https://www.youtube.com/embed/BblpFESySiI" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen></iframe>

## Using Poetry to manage your dependencies and publishing

Talk **Project and package management: Poetry for robots** from RoboCon 2022  
<iframe width="560" height="315" src="https://www.youtube.com/embed/UjzXCDcnTs0" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen></iframe>

## Where to go next

- [Python Libraries](/docs/extending/custom-libraries/python_library) — a written, current guide to writing the keywords themselves.
- [Dependency Management](/docs/building-a-project/dependency-management) — uv, lockfiles, and why most Robot Framework projects need no build backend at all.
- [Documenting Keywords](/docs/building-a-project/documenting-keywords) — writing the docstrings that become your published library's `libdoc` page.
- [GitHub Actions](/docs/ci-and-containers/ci/github-actions) — running your library's own test suite in the same pipeline that publishes it.
- The Robot Framework User Guide's [Extending Robot Framework](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html#extending-robot-framework) chapter for the API these talks build on.

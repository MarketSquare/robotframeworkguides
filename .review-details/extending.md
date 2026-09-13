# Review: Extending Robot Framework

## Fixes applied
| File | Line | Before | After |
|---|---|---|---|
| docs/extending_robot_framework/custom-libraries/python_library.md | 12 | A static library has all of its robot framework keywords defined as python functions. | A static library has all of its Robot Framework keywords defined as Python functions. |
| docs/extending_robot_framework/custom-libraries/python_library.md | 71 | You can add decorators like `@keyword` `@not_keyword` to mark your functions as keywords... | You can add decorators like `@keyword`, `@not_keyword` to mark your functions as keywords... |
| docs/extending_robot_framework/listeners_prerun_api/listeners.md | 77 | When using a class, I recommend to use the same name for the class and the file. | When using a class, I recommend using the same name for the class and the file. |
| docs/extending_robot_framework/listeners_prerun_api/prerunmodifier.md | 20 | ...and it possible to modify executed test suites, test cases and keywords using it | ...and it is possible to modify executed test suites, test cases, and keywords using it. |
| docs/extending_robot_framework/listeners_prerun_api/prerunmodifier.md | 34 | ...but it is the most common ones. | ...but these are the most common ones. |
| docs/extending_robot_framework/listeners_prerun_api/prerunmodifier.md | 49 | ...but it is the most common ones. | ...but these are the most common ones. |
| docs/extending_robot_framework/listeners_prerun_api/rf-api.md | 8 | Access and modify all kinds of Robot Framework objects , e.g. | Access and modify all kinds of Robot Framework objects, e.g. |
| docs/extending_robot_framework/listeners_prerun_api/rf-api.md | 61 | ...need to be set to `True`(or `False`) | ...need to be set to `True` (or `False`) |

## Findings (not fixed)

### EXT-1 Listener v2/v3 import-method claim is outdated for RF 7.1+
- **File:** docs/extending_robot_framework/listeners_prerun_api/listeners.md:58
- **Type:** outdated
- **Severity:** high
- **Detail:** The page states "some methods like `library_import`, `resource_import` and `variables_import` are only available in the v2." This was true through RF 7.0 but is no longer accurate: per the official Robot Framework source docs (`doc/userguide/src/ExtendingRobotFramework/ListenerInterface.rst`, verified via GitHub), "Methods related to library, resource file and variable file imports are new in Robot Framework 7.1" for listener v3, with new signatures `library_import(library, importer)`, `resource_import(resource, importer)`, `variables_import(attrs, importer)` — receiving actual model objects that can be inspected and modified, unlike v2's read-only `(name, attrs)` dict form.
- **Suggested action:** Update the sentence to note that as of RF 7.1, v3 also has `library_import`, `resource_import`, and `variables_import` (with different, object-based signatures than v2), rather than stating they are v2-only.

### EXT-2 Listener v2 template uses an invalid Python class declaration
- **File:** docs/extending_robot_framework/listeners_prerun_api/listeners.md:81
- **Type:** broken-example
- **Severity:** high
- **Detail:** The "Class or Module" example is written as `Class ListenerClass:` (capital "Class"), which is not valid Python — the keyword must be lowercase `class`. Running this file as a listener module would raise a `SyntaxError`. This is inside a fenced code block, not a comment, so it was left unmodified per scope rules and only reported here.
- **Suggested action:** Change `Class ListenerClass:` to `class ListenerClass:`.

### EXT-3 Pre-run modifier "Read Test Names" example has a broken function signature
- **File:** docs/extending_robot_framework/listeners_prerun_api/prerunmodifier.md:83
- **Type:** broken-example
- **Severity:** medium
- **Detail:** The module-based example defines `def start_suite(self, suite):` at module level (not inside a class), yet includes a `self` parameter. Robot Framework would call a module-level `start_suite` with only `(suite)`, so this would raise a `TypeError: start_suite() missing 1 required positional argument` (or similar) when actually run with `--prerunmodifier`. Left unmodified since it is a fenced code block, not a comment.
- **Suggested action:** Remove the stray `self` parameter: `def start_suite(suite):`.

### EXT-4 CopyTest example misuses `list.append()` return value
- **File:** docs/extending_robot_framework/listeners_prerun_api/prerunmodifier.md:155
- **Type:** broken-example
- **Severity:** high
- **Detail:** `test_case = suite.tests.append(test.deepcopy())` — `list.append()` always returns `None`, so `test_case` is `None`, and the following lines `test_case.tags.add("copy")` / `test_case.name = ...` would raise `AttributeError: 'NoneType' object has no attribute 'tags'`. This is the featured "Copy and Modify Tests" example and would fail immediately if a user copies it verbatim.
- **Suggested action:** Rewrite (in a future content pass) to append first, then reference the last element, e.g. `suite.tests.append(test.deepcopy()); test_case = suite.tests[-1]`, or use `test_case = test.deepcopy(); suite.tests.append(test_case)`.

### EXT-5 `ExecutionResult` examples print `stats.passed` under a "Total number of Tests" label
- **File:** docs/extending_robot_framework/listeners_prerun_api/rf-api.md:92-93 and again at 169-170
- **Type:** broken-example / misleading
- **Severity:** high
- **Detail:** Both code samples do:
  ```
  print(f"Number of Failed Tests: {stats.failed}")
  print(f"Total number of Tests: {stats.passed}")
  ```
  The second line's label says "Total number of Tests" but the value used is `stats.passed` (number of passed tests), not the actual total (`stats.total`). This misrepresents the statistics object and would print a wrong/misleading count if run as-is. Occurs identically in two separate examples in the same file, so it looks like a copy-paste bug rather than a one-off typo.
- **Suggested action:** Change `stats.passed` to `stats.total` in both places, or relabel the string to "Number of Passed Tests" if `stats.passed` was actually intended.

### EXT-6 Link labels "Testsuite"/"Testcase" don't match actual Robot Framework API class names
- **File:** docs/extending_robot_framework/listeners_prerun_api/prerunmodifier.md:45-46, 51, 53
- **Type:** wrong
- **Severity:** low
- **Detail:** The table and section headings link-label the model classes as "Testsuite" and "Testcase". Verified against the official API docs (robot-framework.readthedocs.io/en/master/autodoc/robot.model.html) that the actual class names are `TestSuite` and `TestCase` (camel case). Left unfixed because the task scope explicitly forbids changing API names, and this label directly names an API class — flagging instead of guessing at intended casing.
- **Suggested action:** Update the link text to `TestSuite` / `TestCase` to match the real class names.

### EXT-7 Non-Python library example: link text doesn't match the linked repository
- **File:** docs/extending_robot_framework/custom-libraries/non-python_library.md:70
- **Type:** question
- **Severity:** low
- **Detail:** The sentence reads "A complete working example ... can be found on [GitHub / mneiferbag / robot-python-test-library](https://github.com/mneiferbag/robot-rust-test-library)." The visible link text says `robot-python-test-library` but the actual URL/repo is `robot-rust-test-library`. Given the page is specifically about a Rust library, the URL is more likely correct and the display text is the stale/wrong part, but this wasn't fixed since it touches a URL/link-text pairing outside the "prose typo" scope and the correct name couldn't be independently confirmed (repository ownership/existence not verified live).
- **Suggested action:** Verify the repo still exists under that owner/name and correct the display text to `robot-rust-test-library` (or update the URL if the display text is actually correct).

### EXT-8 `releasing_your_own_libraries.md` has no actual packaging guidance to verify
- **File:** docs/extending_robot_framework/custom-libraries/releasing_your_own_libraries.md
- **Type:** outdated / question
- **Severity:** medium
- **Detail:** The task flagged this file as a likely source of stale `setup.py`/`twine` advice, but the page currently contains no written packaging instructions at all — only three embedded RoboCon talk videos (2021/2022) under headings "Creating Python Keywords and Libraries", "Releasing your own Library", and "Using Poetry to manage your dependencies and publishing". Any outdated packaging advice would live inside those videos (not verifiable from text), and the page gives readers no current, text-based guidance on `pyproject.toml`, PyPI trusted publishing, or modern `build`/`twine` usage.
- **Suggested action:** Consider adding a short current-practice summary (pyproject.toml-based packaging, `python -m build`, PyPI trusted publishers/OIDC) as text, since 2021-2022 conference talks alone may show outdated `setup.py`-based workflows to viewers.

## Notes on content quality
This section is technically dense and mostly accurate on the conceptual level (Listener v2 vs v3 distinction, PreRunModifier/SuiteVisitor purpose, robot.api usage), but several of the copy-paste-able code examples contain real bugs that would fail if run verbatim (EXT-2 through EXT-5), which is a bigger problem than prose quality for a "how to extend Robot Framework" section. The listener-version claim about `library_import`/`resource_import`/`variables_import` (EXT-1) is the most consequential factual staleness found, since it directly contradicts current (RF 7.1+) behavior. The `releasing_your_own_libraries.md` page is thin (video links only) and would benefit from written, current packaging guidance.

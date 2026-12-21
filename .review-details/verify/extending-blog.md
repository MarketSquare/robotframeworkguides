# Audit: extending/ (full) + blog/ (links only)

**Scope:**
- `website/docs/080-extending/` — `10-overview.md` (50), `40-listeners.md` (320), `50-prerunmodifier.md` (189), `60-rf-api.md` (192), `30-parsing-results.md` (149), `20-custom-libraries/20-python_library.md` (153), `20-custom-libraries/10-non-python_library.md` (85), `20-custom-libraries/30-releasing_your_own_libraries.md` (351), `20-custom-libraries/_category_.json` (3) — 1492 lines
- `website/blog/` — 23 posts + `authors.yml` (links, images, structure only)

**Date:** 2026-09-13 · RF 7.4.2 (Python 3.12.8, macOS), uv 0.11.15

## Summary

Every Python and Robot Framework snippet in `extending/` was executed against RF 7.4.2, and the entire packaging walkthrough in `docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md` was built, checked with `twine`, installed into a clean venv and run. The packaging walkthrough is accurate — the build output, the wheel listing (byte-for-byte on `__init__.py`), `twine check`, `libdoc list`/`version` and the GitHub Actions version pins all reproduce exactly; its one gap is a verification suite that calls a keyword (`Greet Loudly`) which the page never defines. The worst defects are in `docs/080-extending/60-rf-api.md`, which twice states that `robot.run()` returns an `ExecutionResult` (it returns an `int`) and twice reads `result.statistics.failed` / `.passed`, which raise `AttributeError` in RF 7.4.2 — that page's two headline result-handling examples both crash as written. `run_cli` is shown assigning a return code, but it calls `sys.exit` by default, so the caller's script dies at that line. On the plus side, existing finding **EXT-4** is **refuted**: `suite.tests.append()` is `ItemList.append`, which returns the appended item, and the "Copy and Modify Tests" modifier runs correctly. **EXT-3** is confirmed broken but for a different reason than recorded (`AttributeError: no attribute 'visit_suite'`, not `TypeError`). Also new: a broken User Guide anchor, a "Stop on Failure" listener that demonstrably does not stop anything, a `TestSuite.keywords` property that has not existed for several major versions, and a Rust/PyO3 example written against PyO3 0.18 whose module signature no longer compiles on PyO3 ≥ 0.23 (current 0.29.2). The blog is in good shape: of 97 external URLs and 60 images, exactly one link is dead (a Robocorp Portal page, the company having rebranded to Sema4.ai) and one absolute `docs.robotframework.org` link will break silently on the next deploy because the page it names has moved in the working tree; images, frontmatter, authors, tags, MDX and inter-post links are all clean.

## Part 1 — extending/

### API existence check

All checks run under RF 7.4.2 unless noted.

| Symbol named on page | File:line | Exists in RF 7.4.2? | Evidence |
| --- | --- | --- | --- |
| `robot.api.SuiteVisitor` | docs/080-extending/50-prerunmodifier.md:95,118,162 | ✅ | `dir(robot.api)` lists it |
| `robot.api.ExecutionResult` | docs/080-extending/60-rf-api.md:104,120; docs/080-extending/30-parsing-results.md:48,83,93 | ✅ | imported and used successfully |
| `robot.api.ResultVisitor` | docs/080-extending/60-rf-api.md:120; docs/080-extending/30-parsing-results.md:48,93 | ✅ | subclassed and `result.visit(...)` ran |
| `robot.api.deco.keyword` | docs/080-extending/20-custom-libraries/20-python_library.md:84,99; docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:52 | ✅ | `signature(keyword) = (name=None, tags=(), types=())` |
| `robot.api.deco.not_keyword` | docs/080-extending/20-custom-libraries/20-python_library.md:84 | ✅ | importable |
| `robot.api.deco.library` | docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:52,57 | ✅ | `signature(library) = (scope, version, converters, doc_format, listener, auto_keywords)` |
| `robot.run` | docs/080-extending/60-rf-api.md:63,178 | ✅ exists, ❌ **return type misdescribed** | returns `int` (rc), not `ExecutionResult` — see EB-1 |
| `robot.run_cli` | docs/080-extending/60-rf-api.md:84 | ✅ exists, ❌ **semantics misdescribed** | `run_cli(arguments=None, exit=True)`; exits the process — see EB-3 |
| `Result.statistics` | docs/080-extending/60-rf-api.md:106,184; docs/080-extending/30-parsing-results.md:85 | ✅ (`robot.model.statistics.Statistics`) | — |
| `statistics.failed` / `statistics.passed` | docs/080-extending/60-rf-api.md:107-108, 184-185 | ❌ **does not exist** | `AttributeError: 'Statistics' object has no attribute 'failed'` — see EB-2 |
| `statistics.total.failed/.passed/.total` | docs/080-extending/30-parsing-results.md:86-87 | ✅ | `1 1 2` on a 2-test run |
| `Result.save(path)` | docs/080-extending/30-parsing-results.md:65 | ✅ | wrote `checked_output.xml` |
| `Result.visit(visitor)` | docs/080-extending/60-rf-api.md:156; docs/080-extending/30-parsing-results.md:64,129 | ✅ | — |
| `TestCase.elapsedtime` | docs/080-extending/30-parsing-results.md:57 | ✅ (ms `int`, no DeprecationWarning raised) | `t.elapsedtime == 1`, `t.elapsed_time == 0:00:00.000523`. Modern name is `elapsed_time` (timedelta) |
| `TestCase.status` (settable) | docs/080-extending/30-parsing-results.md:58 | ✅ | status flipped to FAIL and persisted to XML |
| `TestCase.message` (settable) | docs/080-extending/30-parsing-results.md:59 | ✅ | — |
| `TestCase.tags.add()` | docs/080-extending/50-prerunmodifier.md:170 | ✅ | — |
| `TestCase.deepcopy()` | docs/080-extending/50-prerunmodifier.md:169 | ✅ | — |
| `TestSuite.tests` (`TestCases` ItemList, sliceable, assignable) | docs/080-extending/50-prerunmodifier.md:78,99,129,167 | ✅ | slicing + assignment filtered the suite correctly |
| `TestSuite.suites`, `.test_count`, `.id/.name/.source/.doc/.metadata/.setup/.teardown/.parent` | docs/080-extending/50-prerunmodifier.md:73-83 | ✅ (all 11 checked individually) | `hasattr` True for each |
| **`TestSuite.keywords`** | docs/080-extending/50-prerunmodifier.md:84 | ❌ **does not exist** | `hasattr(TestSuite(name='x'), 'keywords') → False` in `robot.model`, `robot.running` **and** `robot.result` — see EB-4 |
| Visitor events `visit_/start_/end_` × `suite/test/keyword` | docs/080-extending/50-prerunmodifier.md:38-46 | ✅ all 9 | present in `dir(robot.model.visitor.SuiteVisitor)` |
| v2 listener methods (`start/end_suite,test,keyword`, `log_message`, `message`, `library_import`, `resource_import`, `variables_import`, `output_file`, `log_file`, `report_file`, `xunit_file`, `debug_file`, `close`) | docs/080-extending/40-listeners.md:126-216 | ✅ template ran clean | `robot --listener` produced no errors |
| v3 listener `library_import(library, importer)` | docs/080-extending/40-listeners.md:76 (version note) | ✅ | fired for BuiltIn and Collections; `importer` is `robot.running.Import(type='LIBRARY', …)` — **the version note is correct** |
| v3 listener `start_keyword` / `end_keyword` | *missing from the v3 template* | ✅ exist | both fired in RF 7.4.2 — see EB-7 |
| `ROBOT_LISTENER_API_VERSION` | docs/080-extending/40-listeners.md:43 | ✅ optional since RF 7 | `robot.output.listeners`: `version = getattr(listener, "ROBOT_LISTENER_API_VERSION", 3)` — see EB-9 |

### 🔴 High — code that fails or APIs that no longer exist

| ID | File:line | Finding | Evidence | Suggested fix |
| --- | --- | --- | --- | --- |
| **EB-1** | `docs/080-extending/60-rf-api.md:97` and `:173-186` | "The `ExecutionResult` object is **returned by the `run` function**" and, again, "The `run` function returns an `ExecutionResult` object", followed by `result = run(...)`, `result.suite.name`, `result.statistics`. `robot.run()` returns an **`int`** return code. The whole final example is unrunnable: `int` has no `.suite`. | `from robot import run; rc = run('t/tests.robot', …)` → `run() returned: <class 'int'> 1`. Confirmed against the docstring of `robot.run` (returns rc). | Say `run()` returns the return code (number of failed tests, 250+ for errors). To get results, read `output.xml` with `ExecutionResult`, or use `robot.running.TestSuite(...).run()` which *does* return a `Result`. Rewrite the "Access Execution Results returned by the run function" section accordingly. |
| **EB-2** | `docs/080-extending/60-rf-api.md:107-108` and `:184-185` | `stats = result.statistics; stats.failed` / `stats.passed` — **`AttributeError` in RF 7.4.2**. The same page's sibling page `docs/080-extending/30-parsing-results.md:86-87` gets this right with `stats.total.failed`. | `AttributeError: 'Statistics' object has no attribute 'failed'`; `stats.total.failed/passed/total → 1 1 2`. | Use `stats.total.failed` / `stats.total.total`. (Also see EB-5 for the label bug on the same lines — EXT-5.) |
| **EB-3** | `docs/080-extending/60-rf-api.md:84-86` | ```rc = run_cli(['--variable', …, 'tests.robot'])``` — `run_cli` has `exit=True` by default, so it calls `sys.exit()`; `rc` is never assigned and nothing after this line in the user's script runs. | `signature(run_cli) = (arguments=None, exit=True)`; a script printing "AFTER" after the call printed "before", ran the suite, then terminated with exit status 1 — "AFTER" never printed. | `rc = run_cli([...], exit=False)`, or drop the assignment and say the call exits the process. |
| **EB-4** | `docs/080-extending/50-prerunmodifier.md:84` | The TestSuite property table lists **`keywords` — "List of keywords in the test suite"**. No such attribute exists on `robot.model.TestSuite`, `robot.running.TestSuite` or `robot.result.TestSuite`; it was replaced by `setup`/`teardown` (already listed two rows above) in the RF 4 model rework. | `hasattr(suite, 'keywords') → False` for all three model classes; `'keywords' in dir(cls) → False` for `robot.model.testsuite`, `robot.result.model`, `robot.running.model`. | Delete the row. |

### 🟠 Medium — outdated or misleading

| ID | File:line | Finding | Evidence | Suggested fix |
| --- | --- | --- | --- | --- |
| **EB-5** | `docs/080-extending/30-parsing-results.md:87` | `print(f"Total number of Tests: {stats.total.passed}")` — label says *Total*, value is *passed*. Same copy-paste bug as **EXT-5**, but on a page EXT-5 does not cover (EXT-5 cites `docs/080-extending/60-rf-api.md` only). | `stats.total.passed == 1` while `stats.total.total == 2` on a 2-test run. | `stats.total.total`. |
| **EB-6** | `docs/080-extending/40-listeners.md:274-287` | Section heading **"Stop on Failure Listener"** and the text "A Listener which **stops the execution** of the test suite if a test fails". It does not stop anything — it prints and blocks on `input()`, then execution continues. (Upstream, this same snippet is titled "pausing execution".) | 3-test suite, second test fails: `A | PASS`, `B Fails` → listener printed, `C After Failure | PASS`, `3 tests, 2 passed, 1 failed`. | Retitle to "Pause on Failure", or implement an actual stop (e.g. `BuiltIn().fatal_error()` / `robot.api.exceptions.FatalError`). |
| **EB-7** | `docs/080-extending/40-listeners.md:222-269` (v3 template) | The v3 template has no `start_keyword`/`end_keyword` (the v2 template right above it does). Since RF 7.0, v3 listeners support `start_keyword`/`end_keyword` plus the control-structure hooks (`start_for`, `start_if`, `start_while`, `start_var`, `start_return`, `start_try`, …). The template as shipped reads as "v3 cannot see keywords", which is no longer true. | A v3 module listener with `start_keyword(data, result)` / `end_keyword(data, result)` fired for every keyword: `V3 START KW: Log` / `V3 END KW: Log PASS`. | Add `start_keyword`/`end_keyword` to the v3 template, and optionally mention the RF 7 control-structure hooks. |
| **EB-8** | `docs/080-extending/50-prerunmodifier.md:143`, `:150-154` | The documented command `robot --prerunmodifier SelectEveryXthTest:3:0 tests` fails to import the modifier unless the CWD happens to be on `PYTHONPATH` — and **RF logs an `[ ERROR ]` and then runs the suite anyway**. For the advertised use case (3 runners each taking a third) every runner silently executes the *full* suite. The `CopyTest` example on the same page correctly uses the `.py` path form. | `[ ERROR ] Importing model modifier 'SelectEveryXthTest' failed: ModuleNotFoundError` followed by `6 tests, 6 passed`. With `--prerunmodifier SelectEveryXthTest.py:3:0` → `T1, T4 … 2 tests`; with `:3:1` → `T2, T5`. The modifier's logic itself is correct. | Use `SelectEveryXthTest.py:3:0` in all four commands (consistent with the `CopyTest` example), or note the `PYTHONPATH` requirement. |
| **EB-9** | `docs/080-extending/20-custom-libraries/10-non-python_library.md:21-54` | The Rust/PyO3 example uses the removed **GIL-Refs** module signature `fn RustyLibrary(_py: Python, m: &PyModule)`. PyO3 0.21 introduced the `Bound` API; **PyO3 0.23 completed the removal of the GIL-Refs API**. Current PyO3 is **0.29.2** (2026-08-28). The page names no PyO3 version, and the linked reference repo pins `pyo3 = "0.18.1"` (2023) — so a reader starting a fresh crate today gets code that does not compile. | crates.io API: `max_stable_version 0.29.2`. PyO3 migration guide (v0.29.2), *"gil-refs feature removed … PyO3 0.23 completes the removal of the 'GIL Refs' API in favour of the new 'Bound' API introduced in PyO3 0.21"*. Upstream `Cargo.toml` of `mneiferbag/robot-rust-test-library`: `pyo3 = "0.18.1"`. **Not compiled locally — no Rust toolchain in this environment**; the verdict rests on the PyO3 migration guide, not on a build. | Update to the Bound API (`fn RustyLibrary(m: &Bound<'_, PyModule>) -> PyResult<()>`), or state explicitly which PyO3 version the snippet targets. |
| **EB-10** | `docs/080-extending/40-listeners.md:41` | Link **"Listener Interface Versions"** points at `…RobotFrameworkUserGuide.html#listener-interface-methods` — that anchor does not exist in the current User Guide, so the link lands at the top of a very long page. The correct anchor is literally the link's own text. | `grep -c 'id="listener-interface-methods"'` on the live User Guide → **0**. Existing listener anchors: `listener-interface`, `listener-interface-versions`, `listener-structure`, `listener-version-2`, `listener-version-3`, `called-listener-methods`, `listener-calling-order`, `listener-examples`, `library-listeners`, … | `#listener-interface-versions`. |
| **EB-11** | `docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:237-248` | The "install the wheel somewhere clean and actually use it" suite calls **`Greet Loudly`**, which is defined nowhere on the page. The library class defines `add_numbers` and `shout`; `src/ExampleLibrary/resources/example.resource` is shown only as a filename — its contents are never given. A reader following the page verbatim gets `No keyword with name 'Greet Loudly' found`. | Reproduced the whole walkthrough; the suite only passes once you *invent* `Greet Loudly` in `example.resource` (`${out}= Shout Hello ${name}` → `HELLO WORLD!`). Everything else in the walkthrough reproduced exactly. | Show the 4-line `example.resource` (it is also what makes the "ship non-Python files" section concrete), or change the suite to call `Shout`. |

### 🟡 Low — cosmetic / consistency

| ID | File:line | Finding |
| --- | --- | --- |
| **EB-12** | `docs/080-extending/40-listeners.md:73-77` | The version note added for **EXT-1** is correct, but the sentence above it still asserts the false claim in the present tense ("However, some methods … are only available in the v2"), so the page says the wrong thing first and corrects itself second. Consider folding the correction into the sentence. |
| **EB-13** | `docs/080-extending/40-listeners.md:43` | "you **need** to define a variable called `ROBOT_LISTENER_API_VERSION`" — since RF 7 it is optional and defaults to **v3**. Evidence: `robot/output/listeners.py`: `version = getattr(listener, "ROBOT_LISTENER_API_VERSION", 3)`; a module listener with only `def start_suite(data, result)` and no version attribute ran and received `(robot.running.TestSuite, robot.result.TestSuite)`. |
| **EB-14** | `docs/080-extending/40-listeners.md:110-114` vs `:96-107` | `ListenerModule.py` has no `ROBOT_LISTENER_API_VERSION` while the class example right above it does — inconsistent given the sentence at line 43 (see EB-13). |
| **EB-15** | `docs/080-extending/40-listeners.md:131-138` (v2 template) | `ROBOT_LIBRARY_SCOPE = "GLOBAL"` and `self.ROBOT_LIBRARY_LISTENER = self` are *library-listener* attributes; they are meaningless in a file used via `--listener` (which is how the page introduces it) and puzzle readers. Same for `ROBOT_LIBRARY_SCOPE` in the v3 template (line 228). Harmless — both templates ran clean. |
| **EB-16** | `docs/080-extending/40-listeners.md:56-63` and `:278-287` | The exact same snippet appears twice on one page (v3 example and "Stop on Failure Listener"). |
| **EB-17** | `docs/080-extending/20-custom-libraries/20-python_library.md:87-93` and `:102-118` | Both decorator snippets are **invalid Python**: the function bodies consist only of `# ...`. `ast.parse` → `SyntaxError: expected an indented block after function definition`. It is the upstream User Guide's elision style, but the page says "You can add decorators like…" and readers copy-paste. Adding `pass` or `...` costs nothing. (`deco2` also defines `example_keyword` twice.) |
| **EB-18** | `docs/080-extending/50-prerunmodifier.md:92-101` | The `ReadTestNames.py` snippet imports `SuiteVisitor` and never uses it (related to EXT-3, below). |
| **EB-19** | `docs/080-extending/50-prerunmodifier.md:15` / `docs/080-extending/10-overview.md:31` | "It is like a 'dry run' of the test suite with the possibility to modify it" — a pre-run modifier is not a dry run; it operates on the parsed model before execution. `--dryrun` is an unrelated RF feature, so the analogy actively misleads. |
| **EB-20** | `docs/080-extending/50-prerunmodifier.md:59-61` | The object table links to `robot.model.*`, but a pre-run modifier is handed `robot.running.*` objects (`robot.running.TestSuite` / `TestCase`), which carry additional attributes. Minor, but `robot.running` is the more useful reference. |
| **EB-21** | `docs/080-extending/30-parsing-results.md:57` | `test.elapsedtime` still works (ms `int`, no DeprecationWarning in 7.4.2) but the modern attribute is `elapsed_time` (a `timedelta`). Using the legacy name dates the example. |
| **EB-22** | repo-wide in scope | readthedocs links are split between `/en/master/` (docs/080-extending/50-prerunmodifier.md, docs/080-extending/60-rf-api.md) and `/en/stable/` (docs/080-extending/30-parsing-results.md, docs/080-extending/60-rf-api.md:113). Both resolve; pick one. `/en/stable/` matches the installed release. |
| **EB-23** | `docs/080-extending/20-custom-libraries/20-python_library.md:2` and `docs/080-extending/20-custom-libraries/10-non-python_library.md:2` | Both files declare `sidebar_position: 0`, so their relative order in the sidebar is undefined/alphabetical by accident. |
| **EB-24** | `docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:57-62` | `@library(scope="GLOBAL", version=__version__)` **and** `ROBOT_LIBRARY_SCOPE`/`ROBOT_LIBRARY_VERSION` class attributes both set the same two things. Harmless (verified: `libdoc version` → `0.1.0`), but it models redundancy; the decorator alone suffices. |

### Python/RF snippets executed

| File:line | Result | Note |
| --- | --- | --- |
| `docs/080-extending/40-listeners.md:47-54` (v2 module listener) | ✅ PASS | printed `Test "Failing Test" failed: boom` |
| `docs/080-extending/40-listeners.md:56-63` (v3 module listener) | ✅ PASS | see EB-6 — it pauses, does not stop |
| `docs/080-extending/40-listeners.md:96-107` (`ListenerClass.py`) | ❌ **SyntaxError** | `Class ListenerClass:` → RF: `[ ERROR ] Taking listener … into use failed: SyntaxError: invalid syntax (line 2)` — **EXT-2 confirmed** |
| `docs/080-extending/40-listeners.md:110-114` (`ListenerModule.py`) | ✅ PASS | runs; no version attr → treated as v3 (EB-13) |
| `docs/080-extending/40-listeners.md:126-216` (v2 template) | ✅ PASS | full run, no errors |
| `docs/080-extending/40-listeners.md:222-269` (v3 template) | ✅ PASS | full run, no errors; missing keyword hooks (EB-7) |
| `docs/080-extending/40-listeners.md:278-287` (Stop on Failure) | ⚠️ runs, wrong behaviour | EB-6 |
| `docs/080-extending/40-listeners.md:293-309` + `:311-313` (ReportListener) | ✅ PASS | wrote the exact markdown table shown |
| `docs/080-extending/50-prerunmodifier.md:92-101` (`ReadTestNames.py`) | ❌ **fails** | `[ ERROR ] Executing model modifier 'module' failed: AttributeError: module 'ReadTestNames' has no attribute 'visit_suite'` — **EXT-3 confirmed broken, different cause** (see below) |
| `docs/080-extending/50-prerunmodifier.md:112-138` (`SelectEveryXthTest`) | ⚠️ logic ✅, documented command ❌ | EB-8 |
| `docs/080-extending/50-prerunmodifier.md:161-172` (`CopyTest`) | ✅ **PASS** | **EXT-4 refuted** — produced `Passing Test`, `Failing Test`, `Passing Test (copy)`, `Failing Test (copy)` |
| `docs/080-extending/50-prerunmodifier.md:174-178` (line-number annotations) | ✅ correct | lines 6-10 of the snippet match the described statements |
| `docs/080-extending/60-rf-api.md:62-66` (`run(...)`) | ⚠️ runs, return type misdocumented | EB-1 |
| `docs/080-extending/60-rf-api.md:83-87` (`run_cli`) | ❌ **exits the process** | EB-3 |
| `docs/080-extending/60-rf-api.md:103-109` (statistics) | ❌ **AttributeError** | EB-2 |
| `docs/080-extending/60-rf-api.md:119-161` (`report.py`) | ✅ PASS | wrote the markdown table; `visit_test` + `end_result` both fired |
| `docs/080-extending/60-rf-api.md:177-186` (results from `run`) | ❌ **AttributeError / TypeError** | EB-1 + EB-2 |
| `docs/080-extending/30-parsing-results.md:46-73` (`ExecutionTimeChecker.py`) | ✅ PASS | `python ExecutionTimeChecker.py 0 output.xml out.xml` → passing test rewritten to `FAIL / Test execution took too long.` and saved |
| `docs/080-extending/30-parsing-results.md:82-88` (statistics) | ✅ PASS | correct API; label bug EB-5 |
| `docs/080-extending/30-parsing-results.md:92-130` (`MyResultVisitor`) | ✅ PASS | — |
| `docs/080-extending/20-custom-libraries/20-python_library.md:26-43` (`DemoLibrary` + suite) | ✅ PASS | keyword received `Named Argument=One Value` as a kwarg |
| `docs/080-extending/20-custom-libraries/20-python_library.md:49-75` (base64 library + suite) | ✅ PASS | `1 test, 1 passed` |
| `docs/080-extending/20-custom-libraries/20-python_library.md:83-94`, `:98-119` (decorators) | ❌ **SyntaxError** (elision) | EB-17 |
| `docs/080-extending/20-custom-libraries/20-python_library.md:123-144` (`Calculate.py` + suite) | ✅ PASS | `1 test, 1 passed` |
| `docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:49-73` + `:79-110` + `uv build` | ✅ **exact match** | output reproduced verbatim, incl. `Building source distribution… / Building wheel from source distribution…` |
| `docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:184-196` (`unzip -l` wheel) | ✅ **exact match** | same 6 entries; `__init__.py` is **654 bytes**, identical to the listing on the page; `dist-info/licenses/LICENSE` present (PEP 639 works with hatchling) |
| `docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:198` (`tar tzf dist/*.tar.gz`) | ✅ PASS | sdist contains `src/…`, LICENSE, README.md, pyproject.toml, PKG-INFO |
| `docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:218-224` (`uv tool run twine check dist/*`) | ✅ **exact match** | both artifacts `PASSED` |
| `docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:231-233` (`uv venv` + `VIRTUAL_ENV=… uv pip install dist/*.whl`) | ✅ PASS | clean venv, 2 packages installed |
| `docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:237-248` (verification suite) | ⚠️ passes only after supplying the missing `Greet Loudly` | EB-11 |
| `docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:200-209` (Resource by package path) | ✅ **claim verified** | `Resource    ExampleLibrary/resources/example.resource` resolved from site-packages, from a suite in an unrelated directory |
| `docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:253-254` (`libdoc list` / `version`) | ✅ PASS | `Add Numbers` / `Shout`, then `0.1.0` — the single-source-of-truth version claim holds |
| `docs/080-extending/20-custom-libraries/30-releasing_your_own_libraries.md:267-306` (GitHub Actions workflow) | ✅ versions current | see below |

**GitHub Actions pins (checked against the GitHub Releases API, 2026-09-13):** `actions/checkout@v7` (latest v7.0.1, 2026-07-20) ✅ · `astral-sh/setup-uv@v10` (latest v10.1.0, 2026-09-10) ✅ · `actions/upload-artifact@v7` (latest v7.0.1, 2026-04-10) ✅ · `actions/download-artifact@v8` (latest v8.0.1, 2026-03-11) ✅ · `pypa/gh-action-pypi-publish@v1.14.2` (latest v1.14.2, 2026-07-29) ✅. No upload-v7/download-v8 incompatibility is documented in the v8 release notes. The three "load-bearing details" (job-scoped `id-token: write`, split build/publish jobs, no username/password) are all accurate, as is the PEP 639 `license`/`license-files` form, the `[tool.hatch.build.targets.wheel] packages` requirement for `src/` layouts, and "files inside the package directory are included; files outside it are not".

### Suspected, unverified

- `docs/080-extending/60-rf-api.md:38` cites `robotidy` and `robocop` as separate tools. They have been consolidated under the Robocop project (Robocop 6 absorbed Robotidy). Not verified against the projects' current docs in this audit — flagged for whoever audits the linting page, which is out of my scope.
- `docs/080-extending/50-prerunmodifier.md:34,49` describe the visitor interface as having "only a subset" of events listed. The full `SuiteVisitor` in 7.4.2 has 55 public methods (incl. `start_group`/`end_group`, `start_var`, `start_try_branch`, …). Not a defect, just noted as context for anyone expanding the list.

## Part 2 — blog/ (links, images, structure only)

23 posts + `authors.yml`; **97 unique external URLs** checked, **60 unique image references** resolved against the filesystem, all frontmatter/authors/tags/MDX scanned. Only one genuinely dead external link, one internal link that will break on the next deploy, and one meaningful redirect. Per the brief, nothing is reported here for being *dated*.

### Broken external links

| ID | Post | Line | URL | Status | Verdict |
| --- | --- | --- | --- | --- | --- |
| **EB-25** | `2023-01-31-robot-framework-use-case-save-me-chatbot-the-legacy-system-is-killing-me.md` | 32 | `https://robocorp.com/portal/robot/robocorp/example-rasa-robot` | **404** (Next.js 404 page: `<title>404: This page could not be found</title>`) | **Broken, permanently.** `robocorp.com` itself now 301s to `https://sema4.ai/` — the company rebranded, so the Portal URL is not coming back. The sibling link on the same line, `https://github.com/robocorp/example-rasa-robot`, is still **200** and can carry the reference on its own. |

No other dead external link in `blog/`.

### Broken images

**None.** All 60 unique `/img/blog/*` references across the 23 posts resolve to real files under `website/static/img/blog/`. All 7 author `image_url` paths in `authors.yml` resolve (`/img/robot-framework_BG_WHT.png`, `/img/blog/authors/{miikka.jpeg, franzhaas.webp, felixdoppel.webp, tatu-kairi.png, jose.webp, eero.jpeg}`); the other three authors (`bjorn`, `christoph`, `krzysztof`) use `https://github.com/<user>.png` avatars, all 200.

### Broken internal links into docs/

| ID | Post | Line | Link | Evidence | Verdict |
| --- | --- | --- | --- | --- | --- |
| **EB-26** | `2026-06-08-robot-framework-use-case-system-level-validation-of-an-embedded-passenger-counting-sensor.md` | 139 (reference [7]) | `https://docs.robotframework.org/docs/different_libraries/requests` | The **deployed** site still serves this (200, pre-restructure build), but the working tree has **no `docs/different_libraries/`** — the page is now `website/docs/040-libraries/70-requests.md`, with no `slug:` in frontmatter and `routeBasePath: '/docs'`, i.e. route `/docs/libraries/requests`. `https://docs.robotframework.org/docs/libraries/requests` currently **404**s (not deployed yet). No `@docusaurus/plugin-client-redirects` is installed or configured, so nothing will catch the old path. Because it is written as an **absolute URL**, `onBrokenLinks: 'throw'` will not flag it at build time either. | **Will break silently on the next deploy.** Should become the relative `/docs/libraries/requests`. |

All 7 relative `/blog/...` inter-post links resolve to existing slugs.

### RoboCorp references

| ID | Post | Line | Reference |
| --- | --- | --- | --- |
| **EB-27** | `2023-01-31-…-save-me-chatbot-the-legacy-system-is-killing-me.md` | 10 | prose: "Tommi Holmgren, the VP of Solutions at **Robocorp**" |
| | same | 22 | prose: "**Robocorp** has built an example…", "**Robocorp** is a company with strong footing in RPA and bot automation" |
| | same | 32 | the two links (one dead — **EB-25**) |
| | same | 52 | prose: "the chatbot solution of **Robocorp**" |

All four are in one 2023 interview post and are **historically accurate statements about a company that existed under that name at the time**, so they are a maintainer judgement call (leave as historical record, or add a note that Robocorp is now Sema4.ai) — not a factual error. The only actionable part is the dead link, EB-25. No RoboCorp references anywhere else in `blog/`, and none in `docs/080-extending/`.

### Structural problems (MDX, frontmatter, authors)

**None found.** Specifically verified clean:

- **Authors:** every `authors:` value used across the 23 posts (`miikka`, `tatu`, `eero`, `felix`, `christoph`, `franz`, `jose`, `krzysztof`, `bjorn`) is defined in `blog/authors.yml`. The key `robotframework` is defined but unused — harmless.
- **Frontmatter:** all 23 posts have well-formed `---` blocks carrying `title`, `date`, `authors`, `tags`, `slug`.
- **Tags:** all inline arrays; there is no `blog/tags.yml`, so inline tags are auto-created — valid.
- **MDX:** scanning outside fenced/inline code found zero bare `<`, zero unclosed tags, zero raw HTML (`<img>`, `<iframe>`, `<a>`: none in any post). The only `{...}` expression in the whole directory is `{/* truncate */}`, present exactly once per post — valid MDX, and it satisfies `onUntruncatedBlogPosts: 'warn'`.

### Moved external links (blog)

| ID | Post | Line | URL | Final URL | Verdict |
| --- | --- | --- | --- | --- | --- |
| **EB-28** | `2022-11-18-robot-framework-transformation-journey.md` | 10 | `https://www.dbschenker.com/global` | `https://www.dsv.com/en/?utm_source=schenker&utm_medium=301` | **Moved to a different company.** DB Schenker was acquired by DSV; the link lands on DSV's homepage, not a Schenker page. Cosmetic for a historical post, but the link no longer supports the sentence it is attached to. |

Not reported as moves (normalisation or same-article moves): `http://robocon.io` → `https://www.robocon.io/`, `construct.readthedocs.io/` → `/en/latest/`, `http://pretalx.com` → https, `eficode.com/blog/…` → `eficode.com/insights/blog/…` (same article, 200).

**Informational, not flagged:** two ticket-voucher URLs redirect to `?voucher_invalid` — `2023-02-21-robocon-2023-intermission.md:78` (`RCON-COMMUNITY-20%`) and `2026-02-19-…robocon-2026-online.md:75` (`PARTNER-20-ONL`). Expired vouchers for past events; the shop itself is 200. Historical by nature.

### Blog external links — status roll-up

**200 (86 URLs):** pretalx.com/robocon-2024/cfp · robocon.io · www.robocon.io/ · /sponsor · /watch-parties · bsonspec.org/spec.html · cert.robotframework.org · cffi.readthedocs.io/en/stable/ · construct.readthedocs.io/ · cx-freeze.readthedocs.io/en/stable/ (+ /script.html) · docs.astral.sh/uv/ · docs.google.com/document/d/1KXEACIO1… · docs.pola.rs/api/python/stable/reference/index.html · docs.python.org/3/library/zipapp.html · docs.python.org/3/reference/datamodel.html#module.\_\_file\_\_ · docs.robotframework.org/docs/different_libraries/requests *(live only — EB-26)* · drive.google.com/drive/folders/1ijjNmuk3… · en.wikipedia.org/wiki/Lagom · en.wikipedia.org/wiki/Numerical_control · forms.gle/ejhif9MrdbXiYX3H7 · forum.robotframework.org · gist.github.com/Tattoo/528eb25… · github.com/frostming/pdm-packer · github.com/hardbyte/python-can · github.com/MarketSquare/ · github.com/MarketSquare/compact_testprogram_distribution · github.com/MarketSquare/robotframework-browser · github.com/robocorp/example-rasa-robot · itxpt.org/specifications/ · labs.sogeti.com/robocon-2025-insights-and-highlights/ · numpy.org · pip.pypa.io/en/stable/reference/requirements-file-format/ · robot-framework.circle.so/c/events-meetups/… · robotframework.org/ · robotframework.org/foundation(/) · robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html · semver.org · setuptools.pypa.io/en/latest/userguide/declarative_config.html · tickets.robotframework.org/rc2022/ · 2× tickets.robotframework.org/…/redeem *(→ ?voucher_invalid)* · www.comlet.de/?lang=en · www.dbschenker.com/global *(→ dsv.com, EB-28)* · www.eficode.com/blog/how-the-experts-… · www.iris-sensing.com/products/automatic-passenger-counting · www.iris-sensing.com/products/irma-6/ · www.itctestweek.org/…/ITC2022_Final_Program.pdf · 5× www.linkedin.com/… *(200, not blocked)* · www.meetup.com/robot-framework-usergroup-munsterland/ · www.robotmk.org/en/blog/robocon25-recap/ · www.ul.com · www.vdv.de/vdv-301-1-…pdfx · www.vdv.de/301-2-sds-…pdfx · www.youtube.com/@RobotFrameworkChannel(/streams) · 6× www.youtube.com/watch?v=… · 3× youtu.be/…

**YouTube videos verified alive via oEmbed** (real titles returned, not merely a 200): `GeJiVcLUxGY`, `tfwd89Am27M`, `6mtIO49k074`, `lKu-9WKtYcg`, `eWOzkWyqF28`, `jwB3Nn4hR1o`, `EKHmPFFu1Q4`, `qRxYO4h_xLw`, `NfsbpohP4Yc`; playlist `PLSK6YK5OGX1DYqe35OX0_CqE1DEP7dI9I` → "RoboCon 2023 - YouTube".

**403, could not verify automatically (not evidence of death):** 23× `medium.com/@RobotFramework/…` (the `medium_url` values — note these sit inside `#` YAML comments in the frontmatter and are inert) · `www.linak.com/` (Akamai bot block) · `www.pexels.com/@brett-sayles/` (Cloudflare challenge).

**404:** `robocorp.com/portal/robot/robocorp/example-rasa-robot` (EB-25).

## Confirmed / refuted existing findings

| ID | Verdict | Evidence |
| --- | --- | --- |
| **EXT-1** (`docs/080-extending/40-listeners.md:58`, v3 lacks `library_import` etc.) | ✅ **confirmed as a real defect, already mitigated** | v3 `library_import(library, importer)` fires in 7.4.2 (`LIB IMPORT v3: Collections / robot.running.Import(type='LIBRARY', name='Collections')`). The version note now on the page (lines 75-77) is factually correct. Residual nit: the wrong sentence still precedes it — EB-12. |
| **EXT-2** (`docs/080-extending/40-listeners.md:81` → now `:98`, `Class ListenerClass:`) | ✅ **confirmed** | `ast.parse` → `SyntaxError: invalid syntax`; RF: `[ ERROR ] Taking listener … into use failed: SyntaxError: invalid syntax (gen_ListenerClass.py, line 2)`. Line number has shifted from 81 to **98**. |
| **EXT-3** (`docs/080-extending/50-prerunmodifier.md:83` → now `:97`, module-level `def start_suite(self, suite)`) | ✅ **confirmed broken — but the recorded cause is wrong** | The failure is not `TypeError` from the stray `self`. RF never gets that far: a *module* used as a model modifier must expose `visit_suite`, so it fails with `AttributeError: module 'ReadTestNames' has no attribute 'visit_suite'. Did you mean: 'start_suite'?` — and **RF logs the error and runs the suite anyway**. Removing `self` alone does **not** fix the snippet. The fix is to make it a `SuiteVisitor` subclass (which is also why the unused `SuiteVisitor` import is there — EB-18). Line number has shifted from 83 to **97**. |
| **EXT-4** (`docs/080-extending/50-prerunmodifier.md:155` → now `:169`, `append()` returns `None`) | ❌ **REFUTED** | `suite.tests` is `robot.model.testcase.TestCases`, an `ItemList`, whose `append` is `def append(self, item) -> T: … return item`. Running the example verbatim as a pre-run modifier produced 4 tests: `Passing Test`, `Failing Test`, `Passing Test (copy)`, `Failing Test (copy)`. The example is correct as written and needs no change. |
| **EXT-5** (`docs/080-extending/60-rf-api.md:93`/`:170` → now `:108`/`:185`, "Total" printing `passed`) | ✅ **confirmed, and worse than recorded** | Both lines have the label bug *and* use a non-existent attribute (EB-2): `stats.passed` raises `AttributeError`. A third instance of the label bug exists on `docs/080-extending/30-parsing-results.md:87` (EB-5), which EXT-5 does not cover. |
| **EXT-6** (`docs/080-extending/50-prerunmodifier.md:45-53` → now `:59-61`, "Testsuite"/"Testcase" labels) | ✅ **confirmed** | Real class names are `TestSuite` / `TestCase` (`robot.model.TestSuite`, `robot.running.TestCase`). The link *anchors* (`#module-robot.model.testsuite`, `#module-robot.model.testcase`, `#module-robot.model.keyword`) all exist and resolve. Line numbers have shifted to **59-61**. Related: EB-20. |
| **EXT-7** (`docs/080-extending/20-custom-libraries/10-non-python_library.md:70` → now `:80`, link text vs URL) | ✅ **confirmed — the text is wrong, the URL is right** | The repo at the URL is genuinely the Rust one: its `Cargo.toml` declares `name = "RustyLibrary"`, `pyo3 = "0.18.1"`, and `src/lib.rs` contains exactly the snippet on the page. There is no `robot-python-test-library` involved. Line number has shifted to **80**. |
| **EXT-8** (packaging walkthrough) | ✅ **new content verified end to end** | Built, twine-checked, installed and executed — see the execution table. Two issues found: EB-11 (undefined `Greet Loudly` in the verification suite) and EB-24 (redundant `@library` + class attributes). All external links, action pins and factual packaging claims on the page hold. The Poetry video (line 340-343) remains a pending maintainer decision, not a new finding. |

## External links checked (extending/, full list)

All checked 2026-09-13 with `curl -sL -A "Mozilla/5.0"`; status is after redirects.

| URL | Status | Note |
| --- | --- | --- |
| `https://github.com/mneiferbag/robot-rust-test-library` | 200 | link *text* wrong (EXT-7) |
| `https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html` | 200 | — |
| `…#listener-interface` | 200 + anchor present | — |
| `…#listener-interface-methods` | 200 but **anchor missing** | **EB-10** |
| `…#listener-version-2`, `…#listener-version-3` | 200 + anchors present | — |
| `…#programmatic-modification-of-test-data` | 200 + anchor present | — |
| `…#extending-robot-framework` | 200 + anchor present | 4 occurrences |
| `…#creating-test-libraries` | 200 + anchor present | 2 occurrences |
| `…#command-line-options` | 200 + anchor present | — |
| `https://robot-framework.readthedocs.io/en/master/autodoc/robot.model.html` `#module-robot.model.visitor` / `.testsuite` / `.testcase` / `.keyword` | 200, all 4 anchors present | — |
| `https://robot-framework.readthedocs.io/en/stable/autodoc/robot.result.html#module-robot.result.visitor` | 200 + anchor present | — |
| `https://robot-framework.readthedocs.io/en/master/index.html` `#module-robot.api`, `#entry-points` | 200, both anchors present | — |
| `https://www.youtube.com/embed/DxqCP_EJJXc` (RoboCon 2021, ×2 pages) | 200 | — |
| `https://www.youtube.com/embed/BblpFESySiI` (RoboCon 2022) | 200 | — |
| `https://www.youtube.com/embed/UjzXCDcnTs0` (Poetry, RoboCon 2022) | 200 | pending maintainer decision, not a defect |
| `https://robotframework.org/embed/?code-gh-url=…Static_Library_With_Class` | 200 | target dir `code-examples/extending_robot_framework/static_library/Static_Library_With_Class` **exists** in the repo |
| `https://robotframework.org/embed/?code-gh-url=…Static_Library_Without_Class` | 200 | target dir **exists** |
| `https://robotframework.org/embed/?codeProject=N4Igdg…` (docs/080-extending/20-custom-libraries/20-python_library.md:148) | 200 | payload is an opaque LZ-string; contents not decoded |
| `https://hatch.pypa.io/latest/config/build/`, `…/version/` | 200 | — |
| `https://pypi.org/classifiers/` | 200 | `Framework :: Robot Framework :: Library` confirmed present upstream |
| `https://peps.python.org/pep-0639/` | 200 | — |
| `https://packaging.python.org/en/latest/guides/writing-pyproject-toml/` | 200 | — |
| `https://docs.astral.sh/uv/` | 200 | — |
| `https://docs.pypi.org/trusted-publishers/`, `…/adding-a-publisher/` | 200 | — |
| `https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/about-security-hardening-with-openid-connect` | 200 → `…/actions/concepts/security/openid-connect` | redirects, but to the same article — cosmetic only |
| `https://github.com/pypa/gh-action-pypi-publish` | 200 | — |
| `https://pypi.org/p/robotframework-examplelibrary` | 200 → `/project/…` | placeholder in a workflow `environment.url`; harmless |
| `https://github.com/your-org/robotframework-examplelibrary` | not checked | deliberate placeholder |
| `https://www.google.com` | 200 | appears only as example `--variable` data |

**Internal links:** all 41 `/docs/...` links in `extending/` resolve to existing files (`extending/*`, `start-here/install`, `building-a-project/dependency-management`, `building-a-project/documenting-keywords`, `ci-and-containers/ci/github-actions`). No broken internal link found.

**RoboCorp references in `docs/080-extending/`:** none (`grep -ni robocorp` → 0 hits).

## Could not verify

- **blog/**: 23 `medium.com/@RobotFramework/…` URLs, `www.linak.com/` and `www.pexels.com/@brett-sayles/` all return **403** to automated requests. A 403 is not evidence of death — these are unverified, not broken. (The Medium URLs are inside `#` YAML comments and are inert regardless.)
- The Rust/PyO3 snippet was **not compiled** — no Rust toolchain (`cargo`/`rustc` not installed). EB-9 rests on the PyO3 migration guide and crates.io version data.
- `robotframework.org/embed/?codeProject=…` (docs/080-extending/20-custom-libraries/20-python_library.md:148): the page loads, but the compressed payload was not decoded, so the embedded example's *content* is unverified.
- Nothing was published to PyPI; the Trusted Publishing flow was verified by reading the documented API/action versions, not by running a release.

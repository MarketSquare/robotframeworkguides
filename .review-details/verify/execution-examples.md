# Audit: execution/ + examples/

**Scope:**
- `website/docs/050-execution/10-command-line.mdx` (255 lines)
- `website/docs/050-execution/40-debugging-and-troubleshooting.mdx` (352 lines)
- `website/docs/050-execution/20-parallel-execution.mdx` (234 lines)
- `website/docs/050-execution/30-rerunning-failed.md` (90 lines)
- `website/docs/090-examples/{10-overview,20-insurance,30-mfa_login,40-restfulbooker,50-todo}.mdx` (184 lines total)
- Read for evidence only, outside edit scope but rendered *inside* these pages:
  `website/static/code-examples/browser/{insurance,ToDo,mfa_login}.robot`, `.../browser/totp.py`,
  `website/static/code-examples/requests/restful_booker.robot`,
  `website/src/components/Grid/ExampleGrid.js`

**Date:** 2026-09-13 · RF 7.4.2 (Python 3.12.8, macOS), pabot 5.2.2, RequestsLibrary 0.9.7, uv 0.11.15
**Read-only audit.** Nothing under `website/` was modified.

## Summary

`command-line.mdx` and `debugging-and-troubleshooting.mdx` hold up extremely well: I re-ran
every exit-code claim, every error message and every option behaviour on 7.4.2 and found **no
factual error** in either page. All 18 internal links plus their anchors resolve, and all 14
external URLs are live.

`parallel-execution.mdx` is the weak page and carries the two 🔴 findings. Its worked example
uses `Test Suite Setup` / `Test Suite Teardown`, which are **not Robot Framework settings** — the
suite runs green with exit 0 while the setups never execute, so a reader copying it gets a
silently broken suite. And its whole PabotLib section is a stale copy of an older pabot README:
in pabot 5.x the server starts by default, the off-switch is `--no-pabotlib` (never mentioned),
and the page's own worked example `--pabotlib --pabotlibhost <ip> --pabotlibport <n>` now resolves
to `pabotlib=False`, i.e. the opposite of what the page says it does.

In `examples/`, all four demo target sites are alive — including `restful-booker.herokuapp.com`,
which I exercised end to end — and the DOM contracts the Browser examples depend on are still
intact (verified selector-by-selector in a real browser; Browser Library itself is not installed
here, so nothing was executed). The defects are in the examples themselves: the Restful Booker
suite's first test now loops over **1342** bookings (~13 minutes, growing), the MFA example needs
an undocumented `pyotp` install, the TodoMVC suite contains a dead copy-paste test, and the
insurance suite declares keyword arguments it then ignores.

The `ExampleGrid` link trap **currently resolves** — verified in a real browser — but only by
accident of `trailingSlash: false`; the bare relative hrefs are still there in the `urls.Example`
field.

## 🔴 High — commands/claims that are wrong, examples against dead targets

| ID | File:line | Finding | Evidence | Suggested fix |
|---|---|---|---|---|
| **EE-1** | `docs/050-execution/20-parallel-execution.mdx:205-206`, and prose at `:201`, `:224-225` | `Test Suite Setup` and `Test Suite Teardown` **are not Robot Framework settings**. The correct names are `Suite Setup` / `Suite Teardown`. This is the page's centrepiece example for the claim that suite setups run once per parallel instance — and it is silently inert: the run still reports PASS and exits `0`, so a reader who copies it concludes the setups ran. | Ran the block verbatim: `[ ERROR ] ... on line 2: Non-existing setting 'Test Suite Setup'.` / `... on line 3: Non-existing setting 'Test Suite Teardown'. Did you mean: Suite Teardown`, then `1 test, 1 passed, 0 failed`, `EXIT=0`. Under `pabot` the same errors reappear prefixed `From Internal Rebot:`. | `Suite Setup` / `Suite Teardown` in the code block and in the two prose sentences. **The claim itself is correct once the syntax is fixed** — with corrected settings and `pabot --testlevelsplit` on a 3-test suite, all three of `out2/pabot_results/{0,1,2}/output.xml` each contain exactly one suite-setup execution. |
| **EE-2** | `docs/050-execution/20-parallel-execution.mdx:89-90`, `:94-95`, `:150` | The PabotLib documentation is obsolete for pabot 5.x. (a) The page presents `--pabotlib` as the flag that *starts* the server; pabot 5.2.2 starts it **by default** and the off-switch is `--no-pabotlib`, which the page never mentions. (b) The page states `--pabotlibhost` "If used with `--pabotlib` option, will change the host listen address of the created remote server" — that behaviour is gone. (c) Consequently the page's own example `pabot --pabotlib --pabotlibhost 192.168.1.111 --pabotlibport 8272 --processes 10 tests` does the **opposite** of what the page promises: it starts no server and tries to connect to a remote one. | `pabot --help` (5.2.2): "PabotLib remote server is started by default…"; `--no-pabotlib  Disable the PabotLib remote server…". Source `pabot/arguments.py:309-311`: `elif arg_name == "pabotlibhost": pabot_args["pabotlib"] = False`. Executed: `parse_args(['--pabotlib','--pabotlibhost','192.168.1.111','--pabotlibport','8272','--processes','10','tests/'])` → `pabotlib= False host= 192.168.1.111 port= 8272`. Also `pabot --pabotlib --pabotlibhost 127.0.0.1 --pabotlibport 8272 …` printed no "Stopping PabotLib process" line, whereas a plain `pabot tests/` did. | Rewrite the section against pabot 5.x: server on by default, `--no-pabotlib` to disable, `--pabotlibhost`/`--pabotlibport` to *connect to* an external instance. Drop the `--pabotlib --pabotlibhost …` example or replace it with the `--no-pabotlib` case. |
| **EE-3** | `docs/090-examples/40-restfulbooker.mdx:31` (embeds `static/code-examples/requests/restful_booker.robot:7-19`) | The first test, `Get Bookings from Restful Booker`, GETs the unbounded booking list and then issues one GET **per booking**. Against the live demo API that is **1342** sequential requests today (the demo DB is shared and grows), ≈13 minutes at the ~0.6 s/request I measured. The page calls these "complete, runnable" examples; in practice the first test does not finish in any reasonable time, and it hammers a shared public demo. | `curl 'https://restful-booker.herokuapp.com/booking?firstname=John'` → 1342 records (unfiltered `/booking` → 3087). `robot restful_booker.robot` was still inside the first test's FOR loop after **2 minutes** (last logged `GET …/booking/1045`, 0.595 s elapsed per request in `output.xml`) and had to be killed. | Slice the list (`Evaluate`/`Get Slice From List`, or `FOR ... IN ... limit`), or drop the per-booking loop and fetch one known booking. Either way the example should be bounded. |

## 🟠 Medium — outdated or misleading

| ID | File:line | Finding | Evidence | Suggested fix |
|---|---|---|---|---|
| **EE-4** | `docs/050-execution/20-parallel-execution.mdx:57-58` | "The default number of processes depends on the number of CPU cores. **(2 processes per core)**" is wrong, and **contradicts the same page** at `:87` ("default max of 2 and cpu count"). The real default is `max(cpu_count(), 2)` — one process per core, with a floor of 2. | `pabot/arguments.py:31`: `return max(multiprocessing.cpu_count(), 2)`. Executed `parse_args(['tests/'])` on a 12-core machine (`sysctl hw.ncpu` = 12) → `'processes': 12`, not 24. | "One process per CPU core, with a minimum of 2." |
| **EE-5** | `docs/050-execution/20-parallel-execution.mdx:60-153` | The `<details>` option dump is a stale copy of an older pabot README and is now incomplete and partly wrong for 5.2.2. **Missing:** `--processtimeout`, `--ordering`, `--pabotprerunmodifier`, `--no-rebot`, `--pabotconsole`, `--no-pabotlib`, and `--processes all`. **Wrong:** the `--pabotlib`/`--pabotlibhost` entries (see EE-2). **Internally inconsistent:** the synopsis at `:63-69` omits `--chunk`, which the page then documents at `:140`. | Diffed against `pabot --help` (5.2.2) in full; see EE-2 evidence. | Replace the dump with a short list of the options the page actually teaches plus "run `pabot --help` for the complete, version-accurate list" — the same pattern `docs/050-execution/10-command-line.mdx:255` already uses for `robot --help`. A verbatim copy of an upstream README will drift again. |
| **EE-6** | `docs/090-examples/30-mfa_login.mdx:17-21` | The "Before you start" note names only Browser Library, but the embedded `totp.py` begins `import pyotp`. `pyotp` is not shipped with Robot Framework or Browser Library, so following the page exactly makes the suite fail at `Library totp.py`. | `static/code-examples/browser/totp.py:1` = `import pyotp`. PyPI metadata for `robotframework-browser` 20.4.0 `requires_dist` contains no `pyotp`. | Add `pip install pyotp` to the note. |
| **EE-7** | `docs/090-examples/40-restfulbooker.mdx:4` (frontmatter `description`) and `:11-14` | Both claim the example demonstrates "reusing a **suite-level session** across test cases". There is no session: `restful_booker.robot` never calls `Create Session` and uses RequestsLibrary's sessionless `GET`/`POST`/`DELETE` with absolute URLs throughout. What is suite-scoped is the `${token}` and `${id}` *variables*. | `grep -c "Create Session" static/code-examples/requests/restful_booker.robot` → 0; every request keyword takes a full `https://restful-booker.herokuapp.com/...` URL (lines 9, 13, 24, 27, 36, 42). | Say "reusing a suite-scoped auth token across test cases" — or, better, change the example to actually use `Create Session`, which is the practice RequestsLibrary recommends and what a reader would expect from an API example. |
| **EE-8** | `docs/090-examples/50-todo.mdx:33` (embeds `static/code-examples/browser/ToDo.robot:22-28`) | `Add Two ToDos And Check Wrong Number Of Items` is a **byte-identical copy** of the preceding test `Add Two ToDos And Check Items` — same documentation, same tags, same two ToDos, same `"2 items left!"` expectation — despite a name promising the *wrong*-count case. A dead copy-paste test in a page whose stated purpose is to model Given/When/Then structure. | `ToDo.robot:14-20` vs `:22-28`, identical apart from the test name. | Either make it assert a genuinely wrong count (and expect the failure), or delete it. |
| **EE-9** | `docs/090-examples/20-insurance.mdx:11-14`, `:32` (embeds `static/code-examples/browser/insurance.robot:37-40`) | The page advertises "breaking a long user journey into small, **reusable** keywords", but `Enter Insurant Data` declares `[Arguments] ${firstname}=Max ${lastname}=Mustermann` and then hardcodes `Fill Text id=firstname **Max**` / `Fill Text id=lastname **Mustermann**`. The arguments are dead — passing anything to the keyword changes nothing. On a page teaching keyword decomposition this models the anti-pattern. | `insurance.robot:38-40`. (By contrast `Select Price Option` at `:63-64` uses its `${price_option}` argument correctly, which makes the defect look like an oversight rather than intent.) | `Fill Text id=firstname ${firstname}` / `Fill Text id=lastname ${lastname}`. |

## 🟡 Low — cosmetic / consistency

| ID | File:line | Finding | Evidence | Suggested fix |
|---|---|---|---|---|
| **EE-10** | `docs/050-execution/30-rerunning-failed.md:85` | Contains a literal **TAB** between `Wait Until Keyword Succeeds` and `3x`. It is the only tab character in the entire docs tree, and it sits two pages away from `docs/050-execution/40-debugging-and-troubleshooting.mdx:220`, which tells readers to "use four spaces consistently". | `grep -nP "\t" docs/050-execution/* docs/090-examples/*` returns exactly this one line. The snippet does execute (a tab is a valid separator). | Four spaces. |
| **EE-11** | `docs/050-execution/30-rerunning-failed.md:33-71` | `robotframework-retryfailed`'s only PyPI release is **0.2.0, 2022-10-09** — it predates RF 6 and RF 7 — and the page recommends it with no maintenance note. **Good news:** I verified it still works on RF 7.4.2. | Installed 0.2.0 into a clean uv venv with RF 7.4.2: `--listener RetryFailed` → `[RETRY] FAIL on 2. retry.`; `--listener RetryFailed:1` → `[ WARN ] Retry 1/2 …` / `Retry 2/2 …` (the `test:retry(2)` tag correctly overrides the listener default, as the page says). GitHub `main` has exactly one commit since release, 2025-04-15, unreleased. | Optional one-liner: "last released 2022; verified working with RF 7.x". No behavioural change needed. |
| **EE-12** | `docs/050-execution/20-parallel-execution.mdx:70` | "these must be before RF options" is over-strict. | `pabot --outputdir oo1 --processes 2 t2/` (pabot option *after* an RF option) ran normally. | Drop or soften. |
| **EE-13** | `docs/050-execution/20-parallel-execution.mdx:58` | "If no number **pro** processes is given" — a German word left in ("of"). | — | "number of processes". |
| **EE-14** | `docs/050-execution/20-parallel-execution.mdx:185` | In `SuiteB.robot`, the test named `Test Case C` logs `Test Case D`. | — | `Log    Test Case C`. |
| **EE-15** | `docs/050-execution/20-parallel-execution.mdx:162-222` | `Sleep   10s` uses **three** spaces throughout while the surrounding `Log    …` lines use four — in a page section immediately about whitespace-sensitive syntax. | — | Four spaces. |
| **EE-16** | `docs/050-execution/20-parallel-execution.mdx:37` | "each process will run a single test case" is only true when processes ≥ tests; with fewer processes each runs several sequentially. | Default is `max(cpu_count,2)`, so a 500-test suite on 8 cores does not get one process per test. | "tests are distributed across the processes" or similar. |
| **EE-17** | `src/components/Grid/ExampleGrid.js:21-22`, `:43` | Text defects rendered on `docs/090-examples/10-overview.mdx`: "**Vehice** Insurance App", "**An** vehicle insurance calculator", "Custom **TOPT** Library". Note `DOCS_REVIEW.md` §2.2 records "Vehice Insurance" → "Vehicle Insurance" as fixed — that fix landed in `libraries.table.js`, not here. | Read in a live browser on `localhost:3001/docs/examples/overview`. | Fix the three strings. Outside my edit scope. |
| **EE-18** | `src/components/Grid/ExampleGrid.js:77`, `:88` | Link formatters emit `target="blank"` rather than `target="_blank"`, so every external grid link reuses one window named "blank" instead of opening a fresh tab. | Read from the rendered DOM. | `target="_blank"`. |
| **EE-19** | `docs/090-examples/20-insurance.mdx:22`; `ExampleGrid.js:24` | `http://sampleapp.tricentis.com/` is plain HTTP and redirects; also `insurance.robot:23` navigates to the same HTTP URL. | `curl -L` → `200 -> https://sampleapp.tricentis.com/101/`. | Use `https://sampleapp.tricentis.com/`. |
| **EE-20** | `static/code-examples/requests/restful_booker.robot:26`, `:46` | Uses `Set Suite Variable`, the pre-RF-7 form. The site's own style guide findings (SG-1) already flag `Set * Variable` in favour of `VAR ... scope=SUITE`. Also `:22` hardcodes booking dates `2022-12-31`/`2023-01-01`. | — | `VAR    ${id}    ${...}    scope=SUITE`; relative dates via DateTime, as the insurance example already does. |
| **EE-21** | `docs/050-execution/_category_.json`, `docs/090-examples/_category_.json` | Both are now **inert**: `sidebars.js` sets every category label explicitly ("Running & Scaling", "Examples") and only autogenerates the *contents*. Editing a label in these files has no visible effect — a quiet trap for the next contributor. | `sidebars.js` (its own header comment explains the switch away from autogenerated categories). | Delete them, or add a one-line comment that the label lives in `sidebars.js`. |
| **EE-22** | `docs/050-execution/30-rerunning-failed.md` | The odd one out in its section: the only `.md` among three `.mdx`, and the only page with no `#` H1 in the body (it relies on the frontmatter `title`, which renders fine but reads differently in the source). Lines 18 and 20 also show the same RoboCon video twice — once as a bare link, once as an iframe. | — | Align with the sibling pages; drop the duplicate bare link. |
| **EE-23** | `docs/090-examples/{20-insurance,30-mfa_login,40-restfulbooker,50-todo}.mdx` | No `sidebar_position`; only `overview.mdx` has one (`0`). The four examples therefore sort alphabetically. Harmless today, but `DOCS_REVIEW.md` §2.2 flags exactly this "no position → alphabetical" class as the mechanical root of the navigation complaints. | Frontmatter of all five pages. | Add explicit positions if a reading order is intended. |
| **EE-24** | `docs/090-examples/10-overview.mdx:7` | `content_type: how-to` on a page that is a one-paragraph intro plus an index grid. Per `DOCS_REVIEW.md` §7.4 the point of the field is to make the Diátaxis purpose visible; an index is neither a how-to nor an explanation. | — | Consider a distinct value, or omit. |
| **EE-25** | `docs/050-execution/10-command-line.mdx:202` | Gives `--exitonfailure` without its short form `-X`, which `docs/050-execution/40-debugging-and-troubleshooting.mdx:135` does give. Minor inconsistency between the two pages that are meant to cross-reference each other. | `robot --help`: `-X --exitonfailure`. | Add `(-X)`, matching the page's own style for `-i`/`-e`/`-d`/`-L`. |

## Commands and snippets executed

All run in `/private/tmp/.../scratchpad/audit-execution/`. Nothing was written inside the repo.

| What | Command | Result |
|---|---|---|
| `Test Suite Setup` block from parallel-execution.mdx, verbatim | `robot --outputdir out1 tests/SuiteA.robot` | `[ ERROR ] Non-existing setting 'Test Suite Setup'` + `'Test Suite Teardown'. Did you mean: Suite Teardown`; `1 test, 1 passed`; **EXIT=0** → EE-1 |
| Same under pabot | `pabot --pabotlib --outputdir outpl tests/` | Same two errors, prefixed `From Internal Rebot:`; run green |
| Suite setup per parallel instance (corrected syntax) | `pabot --testlevelsplit --outputdir out2 t2/` | 3 subprocess dirs, each `output.xml` containing exactly 1 suite-setup run → page's *claim* confirmed |
| pabot option inventory | `pabot --help`, `pabot --version` | 5.2.2 / RF 7.4.2; `--no-pabotlib`, `--processtimeout`, `--ordering`, `--pabotprerunmodifier`, `--no-rebot`, `--pabotconsole`, `--processes all` all absent from the docs → EE-2, EE-5 |
| Default process count | `python3 -c "parse_args(['tests/'])"`; `sysctl -n hw.ncpu` | `processes: 12` on 12 cores → EE-4 |
| Documented PabotLib example | `parse_args(['--pabotlib','--pabotlibhost','192.168.1.111','--pabotlibport','8272',…])` | `pabotlib=False` → EE-2 |
| PabotLib on/off observation | `pabot tests/` vs `pabot --pabotlib --pabotlibhost 127.0.0.1 --pabotlibport 8272 tests/` | "Stopping PabotLib process" present / absent → EE-2 |
| pabot option after RF option | `pabot --outputdir oo1 --processes 2 t2/` | Ran fine → EE-12 |
| Exit codes: help/version | `robot --help`, `robot --version`, `rebot --version` | `251` each → docs/050-execution/10-command-line.mdx:38 + table ✅ |
| Exit code: failure count | 2 failing tests | `2` ✅ |
| Exit code: `--nostatusrc` | `robot --nostatusrc fail.robot` | `0` ✅ |
| Exit code: options after paths | `robot -d o4 t3.robot --variablefile vars.json` | `252` → "Options come before the paths" ✅ |
| Exit code: empty selection | `robot --include nosuch`; then `+ --runemptysuite` | `252`, then `0` ✅ |
| Exit code: empty suite | suite with only `Documentation` | `252` ✅ |
| `--timestampoutputs` | `robot -d o7 -T t3.robot` | `output-20260913-001422.xml`, `log-…html`, `report-…html` → `YYYYMMDD-hhmmss` ✅ |
| `--skip` | `robot --skip not-ready skipt.robot` | `2 tests, 1 passed, 0 failed, 1 skipped`, "Test skipped using 'not-ready' tag." ✅ |
| JSON variable file | `robot --variablefile vars.json t3.robot` | exit `0`, `${JSONVAR}`/`${NUM}` resolved → confirms the "Python or YAML only" gap |
| `rebot --merge` differing roots | `rebot --merge o3/output.xml o6/output.xml` | `[ ERROR ] Cannot merge outputs containing different root suites. Original suite is 'T3' and merged is 'Fail'.` ✅ |
| `rebot` exit codes | `rebot -d m2 o6/output.xml` | `2` (same scheme as `robot`) ✅ |
| Full rerun workflow | `robot --output original.xml` → `robot --rerunfailed original.xml --output rerun.xml` → `rebot --merge` | Rerun selected exactly the 1 failed test; merge succeeded ✅ |
| `--exitonfailure` inflation | 3-test suite, 1 real failure | All three reported FAIL; **exit `3`** ✅ (confirms existing finding) |
| `--exitonerror` | broken `Library NoSuchLibrary`, keyword never used | without: **exit `0`**; with `--exitonerror`: exit `1` ✅ (confirms existing finding) |
| `--skipteardownonexit` | `--exitonfailure [--skipteardownonexit]` with `[Teardown]` on the failing test | teardown ran 0× with the flag, 1× without → debugging page ✅ |
| `--debugfile` format | `robot --debugfile debug.txt -d o14 j.robot` | `2026-09-13 00:21:10.247516 - INFO - +-- START KEYWORD: BuiltIn.Set Log Level [ DEBUG ]` — matches the quoted sample, and lands in `--outputdir` ✅ |
| `Set Log Level` / `Reset Log Level` | RF snippet | `PREV=INFO`, `P2=INFO`; `BuiltIn.reset_log_level` exists on 7.4.2 ✅ |
| `--dryrun` table | undefined variable; wrong arg count; ambiguous keyword; bad setting | `PASS` / `FAIL … expected 1 argument, got 2` / `FAIL … Multiple keywords` / `[ ERROR ] Non-existing setting` — all four rows ✅ |
| Error catalogue, verbatim | typo keyword, single-space separator, empty keyword name, misspelled setting, singular section header, ambiguous keyword + both fixes | Every message reproduced **character-for-character** as quoted; `Fully Qualified Name` and `Search Order Decides` both PASS ✅ |
| Restful Booker example, live | `robot restful_booker.robot` | Auth + GETs succeeded against the live API; killed after 2 min still inside the first test's loop → EE-3 |
| Order dependency | `robot --test "Delete Booking" restful_booker.robot` | `FAIL — Variable '${id}' not found.` → confirms EX-1 |
| RetryFailed listener on RF 7.4.2 | clean uv venv: `robot --listener RetryFailed[:1] r.robot` | `[RETRY] FAIL on 2. retry.`, `[ WARN ] Retry 1/2 … 2/2 …` → works → EE-11 |
| `Wait Until Keyword Succeeds` incl. `strict:` | docs/050-execution/30-rerunning-failed.md:83-85 verbatim | All three lines PASS; `strict: 200ms` is real (`Keyword 'Fail' failed after retrying 3 times`) ✅ |

## ExampleGrid link check

**They resolve today.** Verified in a real browser against the running dev server
(`http://localhost:3001/docs/examples/overview`) by reading every `<a>` inside `.gridjs`:

- The **Icon** and **Name** columns build their href from `localpage`, which now holds
  **absolute** paths (`/docs/examples/todo`, …). Those are safe.
- The remaining trap is the `urls.Example` field, which still holds **bare relative** values
  (`"todo"`, `"insurance"`, `"restfulbooker"`, `"mfa_login"`) rendered as raw `<a href=todo>`
  in the URLs column. All four resolved correctly — `href="todo"` → `http://localhost:3001/docs/examples/todo`
  — because `docusaurus.config.js:40` sets `trailingSlash: false`, so the page's own URL is
  `/docs/examples/overview` (no slash) and the relative base is `/docs/examples/`.
- All five resolved paths return HTTP 200: `/docs/examples/{todo,insurance,restfulbooker,mfa_login}`
  and `/code-examples/browser/totp.py`.
- All eight referenced assets exist on disk (`static/img/examples/*.png`, `static/icons/*.svg`).

**But the trap is intact.** Those four hrefs are invisible to Docusaurus' `onBrokenLinks: 'throw'`
because they live in a gridjs HTML string. They survive only on two coincidences: `trailingSlash:
false`, and `examples/` sitting exactly one level below the overview page. Flipping
`trailingSlash` to `true`, or moving `examples/`, breaks all four **silently** — no build error, no
404 in CI. Recommended: change `urls.Example` to the same absolute paths already used in
`localpage` (or reuse the `localpage` value), which removes the dependency on both coincidences.

## Demo target sites

| Site | Used by | Status |
|---|---|---|
| `https://todomvc.com/examples/react/dist/` | `docs/090-examples/50-todo.mdx` / `ToDo.robot:60` | **Live.** Selectors verified against the shipped `app.bundle.js`: `input.new-todo` (`className: o?"edit":"new-todo"`), `span.todo-count` (`<span className="todo-count">${n} items left!`), `input.toggle` (`className:"toggle"`). Footer text format matches the `"2 items left!"` / `"1 item left!"` assertions. |
| `https://sampleapp.tricentis.com/101/` | `docs/090-examples/20-insurance.mdx` / `insurance.robot` | **Live** (HTTP → HTTPS redirect, EE-19). Verified in a real browser: **all 33** element IDs the suite uses exist; `div.main-navigation` with an "Automobile" item exists; the exact option texts the suite selects are all present — `make`→Audi, `insurancesum`→`7.000.000,00`, `meritrating`→`Bonus 1`, `damageinsurance`→`No Coverage`, `courtesycar`→`Yes`, `country`→Germany, `occupation`→Employee, `[value="Silver"]`, "Cliff Diving", and the `quote.php` endpoint the `Promise To Wait For Response` matcher waits on. |
| `https://restful-booker.herokuapp.com/` | `docs/090-examples/40-restfulbooker.mdx` / `restful_booker.robot` | **Live and functional** — notable, since Heroku's free tier shutdown killed many such demos. Exercised end to end: `POST /auth` returned a token, `GET /booking` returned 3087 records, per-booking GETs returned 200 with the documented JSON shape. The problem is volume, not liveness (EE-3). |
| `https://seleniumbase.io/realworld/login` | `docs/090-examples/30-mfa_login.mdx` / `mfa_login.robot` | **Live and unchanged.** The page still serves `id="username"`, `id="password"`, `id="totpcode"`, the "Sign in" button, **and the exact credentials the example hardcodes** — `demo_user` and the TOTP secret `GAXG2MTEOR3DMMDG` are both printed on the page. |

Browser Library and SeleniumLibrary are **not installed** in this environment, so none of the three
web examples was executed. The verification above is a DOM-contract check in a real browser, not an
end-to-end run; a genuine run could still fail on timing, `Promise To`/`Wait For Response`
behaviour, or Browser-version-specific selector-strategy syntax (e.g. the `>> ..` parent hop at
`ToDo.robot:82`, which I could not verify).

## External links checked

Browser User-Agent, follow redirects.

| URL | Status | Verdict |
|---|---|---|
| `http://sampleapp.tricentis.com/` | 200 → `https://sampleapp.tricentis.com/101/` | Live; see EE-19 |
| `https://seleniumbase.io/realworld/login` | 200 | Live |
| `https://restful-booker.herokuapp.com/` | 200 | Live |
| `https://todomvc.com/` | 200 | Live |
| `https://todomvc.com/examples/react/dist/` | 200 | Live |
| `https://github.com/mwinteringham/restful-booker` | 200 | Live |
| `https://github.com/tastejs/todomvc` | 200 | Live |
| `https://github.com/mkorpela/pabot` | 200 | Live (×3 occurrences) |
| `https://github.com/MarketSquare/robotframework-retryfailed` | 200 | Live; last release 2022 (EE-11) |
| `https://github.com/MarketSquare/robotframework-browser` | 200 | Live (ExampleGrid) |
| `https://github.com/MarketSquare/robotframework-requests/` | 200 | Live (ExampleGrid) |
| `https://github.com/robotframework/PythonRemoteServer` | — | in the stale option dump (EE-5) |
| `https://robotcode.io` | 200 | Live |
| `https://pypi.org/project/robotframework-debuglibrary/` | 200 | Live; **2.5.0** — the version the page states, correct |
| `https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html` (+ `#executing-test-cases`, `#merging-outputs`, `#all-command-line-options`, `#argument-files`) | 200 | Live |
| `https://robotframework.org/robotframework/latest/libraries/BuiltIn.html#Wait%20Until%20Keyword%20Succeeds` | 200 | Live |
| `https://youtu.be/537Os9GVXLk` + `youtube.com/embed/537Os9GVXLk` | 200 | Live — oEmbed title "HOW TO! Rerun failed testcases in Robot Framework", matches the link text |
| `https://www.youtube.com/embed/i0RV6SJSIn8` | 200 | Live — oEmbed title "RoboCon 2018 - Parallel test execution with Pabot", matches "the video from RoboCon 2018" |

**Internal links:** all 18 `/docs/...` targets in scope return 200 on the dev server, and both
deep anchors exist in their target files — `#debug` in `docs/010-start-here/40-editors/10-vscode.mdx:99` and
`docs/010-start-here/40-editors/20-pycharm.mdx:79`, `#what-the-three-files-are` in `docs/010-start-here/60-run-and-read-results.mdx:108`.

No `robotframework.org` SPA false positives arose: every such URL is a static generated
`.html` page under `/robotframework/latest/` and returned a real 200.

## Confirmed / refuted existing findings

| Existing | Verdict | Fresh evidence |
|---|---|---|
| **EX-1** `docs/090-examples/40-restfulbooker.mdx` tests are order-dependent | ✅ **Confirmed, hard evidence** | `robot --test "Delete Booking" restful_booker.robot` → `FAIL — Variable '${id}' not found.` `Delete Booking` consumes `${id}` set by `Create a Booking`, and `${token}` from the suite setup. Any `--test`, `--include`, `--rerunfailed` or `pabot --testlevelsplit` run breaks it — which is awkward, because `pabot --testlevelsplit` is exactly what the sibling `docs/050-execution/` page teaches. |
| **EX-2** EOL Python 3.8 in an examples CI snippet | ⛔ **Refuted / no longer applicable** | No CI snippet, no `python-version`, and no `3.8` anywhere in `docs/090-examples/` or in the embedded `code-examples` used by these pages. `grep -rn "3\.8\|python-version" docs/090-examples/ static/code-examples/{browser,requests}/*` → no matches. The examples pages were rewritten; the snippet is gone. |
| **EX-4** `${HEADLESS}` inconsistently `false` / `False` | ✅ **Confirmed, still present** | `insurance.robot:7` → `false`; `ToDo.robot:11`, `mfa_login.robot:11`, `demo_page.robot:11` → `False`. Purely cosmetic: RF's boolean argument conversion accepts both case-insensitively, and `Browser.New Browser` declares `headless: bool`, so both forms work. Severity 🟡. |
| `docs/050-execution/10-command-line.mdx` describes `--exitonfailure` without the failure-count inflation | ✅ **Confirmed** | 3-test suite, one real failure, `--exitonfailure` → all three reported `FAIL` ("Failure occurred and exit-on-failure mode is in use."), **exit `3`**. `docs/050-execution/10-command-line.mdx:199-203` says only "stop the run as soon as anything fails" while `:189` tells readers the code is a failure count — so the two statements together actively mislead. `docs/050-execution/40-debugging-and-troubleshooting.mdx:141-148` already documents it correctly; a cross-link would close the gap. |
| `docs/050-execution/10-command-line.mdx` describes `--exitonerror` without the green-at-exit-0 trap | ✅ **Confirmed** | `Library NoSuchLibrary`, keyword never called: without the flag → `[ ERROR ] … Importing library 'NoSuchLibrary' failed`, suite PASS, **exit `0`**; with `--exitonerror` → exit `1`. `docs/050-execution/10-command-line.mdx:205` is one sentence and omits the consequence entirely. |
| `docs/050-execution/10-command-line.mdx:155` mentions only Python/YAML variable files, omitting JSON (RF 6.1+) | ✅ **Confirmed** | `robot --variablefile vars.json` resolved `${JSONVAR}` and `${NUM}`, exit `0`. Worth noting for the fix: **`robot --help` itself is stale here** — RF 7.4.2 prints `-V --variablefile path *  Python or YAML file file to read variables from.` (including a duplicated "file"). So "it matches `robot --help`" is not a defence, and the page can be *more* accurate than the help text. |

`debugging-and-troubleshooting.mdx` was checked as instructed and I found **nothing wrong with
it** — every quoted message reproduced verbatim, every behavioural claim (dry-run table,
`--skipteardownonexit` on the triggering test's own teardown, `DEBUG:INFO` viewer default, exit
codes, `Set Log Level` return value, `Reset Log Level` since 7.0, `--debugfile` line format) held
under execution, and its `robotframework-debuglibrary` version (2.5.0) is current. It is also the
only page in scope whose `applicable_versions` is specific rather than
`version-independent` — which, given EE-2 and EE-5, is exactly the field
`parallel-execution.mdx` most needs.

## Could not verify

- **End-to-end execution of the three Browser Library examples.** Browser Library and
  SeleniumLibrary are not installed. I verified target-site liveness and the DOM contract in a
  real browser instead (see "Demo target sites"), but timing behaviour, `Promise To` /
  `Wait For Response`, and Browser-version-specific selector syntax remain unexercised.
  Specifically unverified: the parent-hop selector `Click    "${todo}" >> .. >> input.toggle`
  (`ToDo.robot:82`), and the `Wait For Elements State    "Sending e-mail success!"` /
  `Click    "OK"` confirmation dialog at the end of the insurance flow — the success text is
  injected by JS only after a real submission, so it does not appear in the static DOM.
- **The MFA example's actual login.** `pyotp` is not installed and Browser Library is absent.
  The page's target, credentials and TOTP secret are all still present on the live demo, so the
  example is plausible, but the TOTP round-trip was not performed.
- **Whether `--pabotlib` is formally deprecated or merely tolerated** in pabot 5.2.2. It is still
  accepted (and `--pabotlib` + `--no-pabotlib` together raise `DataError`), but `pabot --help`
  no longer lists it. Fixing EE-2 does not depend on the answer.
- **The full `--chunk` caveat** ("chunking is skipped if an ordering file is provided") was read
  from `pabot --help`, not executed.

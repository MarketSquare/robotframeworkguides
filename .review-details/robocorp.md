# Review: RoboCorp / Sema4.ai reference removal

## Complete inventory of RoboCorp references found

Line numbers refer to the ORIGINAL (pre-edit) files.

| File | Line | Reference | Product | Action taken |
|---|---|---|---|---|
| docs/getting_started/ide.mdx | 44-45 | `[Robot Framework Language Server](https://marketplace.visualstudio.com/items?itemName=robocorp.robotframework-lsp)` + "no longer maintained" note | RF Language Server (VS Code) | removed; bullet list now only lists RobotCode |
| docs/getting_started/ide.mdx | 113-126 | `<TabItem>` "Robot Framework Language Server" with install steps and `/img/rflsp.png` | RF Language Server (VS Code) | removed; the surrounding `<Tabs>` had only one remaining tab and was unwrapped into plain prose |
| docs/getting_started/ide.mdx | 115 | marketplace link `robocorp.robotframework-lsp` | RF Language Server | removed |
| docs/getting_started/ide.mdx | 119 | image `/img/rflsp.png` | RF Language Server screenshot | removed (image file now unreferenced — see RC-4) |
| docs/getting_started/ide.mdx | 123 | "Search for `Robot Framework Language Server`" | RF Language Server | removed |
| docs/getting_started/ide.mdx | 135 | `[Robot Framework Language Server](https://plugins.jetbrains.com/plugin/16086-...)` | RF Language Server (IntelliJ) | replaced with RobotCode JetBrains plugin (plugin 26216) |
| docs/getting_started/ide.mdx | 156-165 | `##### Robot Framework Language Server` heading + install steps (duplicated the tab below) | RF Language Server (IntelliJ) | removed; the duplicated content was folded into a new `RobotCode` tab |
| docs/getting_started/ide.mdx | 168-181 | `<TabItem>` "Robot Framework Language Server" incl. "no longer maintained" warning | RF Language Server (IntelliJ) | replaced by a `RobotCode` tab with the same install/debug-config steps |
| docs/getting_started/ide.mdx | 218 | heading `### PyCharm with Robot Framework Language Server` | RF Language Server | replaced with `### PyCharm` (see RC-3 about the screenshots) |
| docs/getting_started/rpa.md | 5 | frontmatter `description: Use rcc to create a new RPA project` | RCC | replaced with "Get started with Robotic Process Automation using Robot Framework" |
| docs/getting_started/rpa.md | 15 | "With RCC environment caching and wrapping features, you can lock down your dependencies…" | RCC | replaced with vendor-neutral guidance (pinned lock file via pip/uv/Poetry/conda, or a container image) |
| docs/getting_started/rpa.md | 50 | "an extension that's call a language server protocol" | generic LSP mention (not a product) | left (rephrased for grammar) — it refers to the protocol, not the Robocorp product |
| docs/getting_started/rpa.md | 53 | "Language Server Protocol extensions bring in code completion…" | generic LSP mention | left — protocol, not product |
| docs/getting_started/rpa.md | 52 | heading "Robot Framework LSP extensions for VS Code" | reads like the RFLS product name | renamed to "Robot Framework extensions for VS Code" |
| docs/different_libraries/how_to_find_library.md | 40 | `[RPA Framework](https://rpaframework.org/)` in Windows desktop UI list | RPA Framework | replaced with [PlatynUI](https://github.com/imbus/robotframework-platynui) |
| docs/different_libraries/how_to_find_library.md | 54 | `[RPA Framework JavaAccessBridge](https://rpaframework.org/libraries/javaaccessbridge/index.html)` | RPA Framework | removed — no credible maintained community equivalent found (see RC-5); the remaining three Java bullets still read correctly |
| docs/using_rf_in_ci_systems/ci/github-actions.md | 102 | `rpaframework-core==11.3.3` in the example `requirements.txt` | RPA Framework | removed from the example dependency list |
| docs/using_rf_in_ci_systems/ci/github-actions.md | 103 | `rpaframework-recognition==5.2.4` | RPA Framework | removed from the example dependency list |
| docs/different_libraries/rpa.md | 3,4,9,14,19,20,25,26,27,28,29 | whole page (title, intro, "Sponsored by Robocorp", Control Room, Developer Tools, all 5 links) | RPA Framework / Robocorp Control Room / Robocorp Docs | **left untouched** — the entire page is a Robocorp product page; needs a human decision, see below |
| docs/different_libraries/libraries.table.js | 19, 26 | `title: "RPA Framework"`, `url: "https://github.com/robocorp/rpaframework"` | RPA Framework | **out of scope, needs follow-up** (not in my file list) — see RC-1 |

## Replacements used

| Replaced | With | Verified at (URL) | Maintained? |
|---|---|---|---|
| Robot Framework Language Server (VS Code, `robocorp.robotframework-lsp`) | RobotCode (`d-biehl.robotcode`) | https://marketplace.visualstudio.com/items?itemName=d-biehl.robotcode (HTTP 200), https://robotcode.io/ (HTTP 200), https://github.com/robotcodedev/robotcode | Yes — actively maintained, supports RF 7+, developed with the Robot Framework Foundation |
| Robot Framework Language Server (IntelliJ plugin 16086) | RobotCode – Robot Framework Support (JetBrains plugin 26216) | https://plugins.jetbrains.com/plugin/26216-robotcode--robot-framework-support (HTTP 200) | Yes — same project as the VS Code extension |
| RCC (environment caching / dependency locking) | vendor-neutral wording: pinned lock file (pip / uv / Poetry / conda) or a container image | n/a — generic, no product recommended | n/a |
| RPA Framework (general desktop UI automation bullet) | PlatynUI (`robotframework-PlatynUI`) | https://pypi.org/pypi/robotframework-platynui/json — version 0.9.2, uploaded 2025-11-04; https://github.com/imbus/robotframework-platynui | Yes — released Nov 2025. **Caveat:** upstream describes it as not yet recommended for production use; it is listed as one option among FlaUI/Sikuli/ImageHorizon, not as *the* recommendation. Drop this bullet if you'd rather not list a pre-1.0 library. |
| RPA Framework JavaAccessBridge | *(nothing)* | — | No verified maintained community Java Access Bridge library for Robot Framework exists; the bullet was removed rather than substituted |
| `rpaframework-core`, `rpaframework-recognition` in the CI example | *(nothing)* | — | Removed; nothing in that workflow example used them |

Note on the RPA Framework project status: `rpaframework-core` is still being released on PyPI (13.0.1, 2026-06-29) by Sema4.ai maintainers, so it is not technically abandoned. It was still removed per the explicit instruction to strip Robocorp/Sema4.ai products.

## Pages needing a bigger decision (NOT done)

### docs/different_libraries/rpa.md — entire page is a Robocorp product page
Every line of the page is about RPA Framework and Robocorp (intro, "Sponsored by Robocorp", "Optimized for Robocorp Control Room and Developer Tools", plus five links, two of which point at `robocorp.com`). There is nothing left after removing the Robocorp content, so this is a delete-or-fundamentally-rewrite decision, not an edit. **Left completely untouched.**

Recommendation — pick one:
1. **Delete the page** and remove its sidebar entry. Note: `docs/getting_started/rpa.md` line 28 links to it as `[RPA libraries](/docs/different_libraries/rpa)`, and that link must be repointed (probably to `/docs/different_libraries/how_to_find_library`) or Docusaurus will fail the broken-link check on build. There may be further inbound links outside my scope.
2. **Rewrite it vendor-neutrally** as "RPA with Robot Framework" — a short page explaining that RPA automation reuses ordinary Robot Framework libraries (Browser/Selenium for web, Requests for APIs, FlaUI/PlatynUI/ImageHorizon for desktop) and pointing at `how_to_find_library`. This keeps the URL and the inbound link alive; my preference.

Either way it also requires touching `docs/different_libraries/libraries.table.js` and possibly the sidebar config, which are outside my scope.

## Typo/grammar fixes applied

Line numbers are the original ones.

| File | Line | Before | After |
|---|---|---|---|
| docs/getting_started/ide.mdx | 94 | `We strongly recommend to only install [RobotCode](https://robotcode.io)` (no full stop) | `…[RobotCode](https://robotcode.io).` |
| docs/getting_started/ide.mdx | 105 | `2. Click on Extensions icon or press …` | `2. Click on the Extensions icon or press …` |
| docs/getting_started/ide.mdx | 109 | `Check out this extended Tutorial about Robot Code` | `Check out this extended tutorial about RobotCode:` |
| docs/getting_started/ide.mdx | 43 | `[Robot Code](https://robotcode.io)` (inconsistent product name) | `[RobotCode](https://robotcode.io)` |
| docs/getting_started/ide.mdx | 144 | `There two installation approaches` | `There are two installation approaches:` |
| docs/getting_started/ide.mdx | 145 | `The recommended one by JetBrains using the Toolbox App.` | `The one recommended by JetBrains, using the Toolbox App.` |
| docs/getting_started/ide.mdx | 146 | `stand alone installation` | `stand-alone installation` |
| docs/getting_started/ide.mdx | 162/164 | `to run current test suite` / `to run current test case` | `to run the current test suite` / `to run the current test case` |
| docs/getting_started/rpa.md | 22 | `have an editor / IDE up-n-and running` | `have an editor / IDE up and running` |
| docs/getting_started/rpa.md | 23 | `check out the resources and libraries -part.` | `check out the resources and libraries part.` |
| docs/getting_started/rpa.md | 50 | `you need an extension that's call a language server protocol. Essentially it is…` | `you need an extension that implements the Language Server Protocol. Essentially, it is…` |
| docs/getting_started/rpa.md | 54 | `There are a few options here but we recommend Robot Code. It is important to **remember only to install one** as multiple extensions will cause problems:` | `There are a few options here, but we recommend RobotCode. It is important to **remember only to install one**, as multiple extensions will cause problems:` |
| docs/getting_started/rpa.md | 58/60 | `label="Robot Code"` / `Get Robot Code here` | `label="RobotCode"` / `Get RobotCode here` |
| docs/different_libraries/how_to_find_library.md | 9 | `That's the main question, when searching for a library` | `That's the main question when searching for a library` |
| docs/different_libraries/how_to_find_library.md | 10 | `there are libraries out there, which use image and text recognition` | `there are libraries out there which use image and text recognition` |
| docs/different_libraries/how_to_find_library.md | 11 | `natively via it's exposed interfaces` | `natively via its exposed interfaces` |
| docs/different_libraries/how_to_find_library.md | 28 | `### Does if offer a User Interface ?` | `### Does it offer a User Interface?` |
| docs/different_libraries/how_to_find_library.md | 29 | `slow and heavy on the maintenance` | `slow and heavy on maintenance` |
| docs/different_libraries/how_to_find_library.md | 31 | `That's where the used technology becomes important.` | `That's where the technology used becomes important.` |
| docs/different_libraries/how_to_find_library.md | 35 | `general windows desktop automation or image based automation` | `general Windows desktop automation or image-based automation` |
| docs/using_rf_in_ci_systems/ci/github-actions.md | 92 | `installs the dependencies specified in requirements.txt and a local package.` | `installs the dependencies specified in requirements.txt.` (no local package is installed in the workflow) |

## Findings (not fixed)

### RC-1 libraries.table.js still lists RPA Framework and links to github.com/robocorp
- **File:** docs/different_libraries/libraries.table.js:19, :26
- **Type:** out-of-scope-hit
- **Severity:** medium
- **Detail:** The library table data file still contains a `RPA Framework` entry pointing at `https://github.com/robocorp/rpaframework`. It is outside my assigned scope, so I did not touch it. If `docs/different_libraries/rpa.md` is deleted, this entry may also drive a link to that page.
- **Suggested action:** Remove or repoint the entry together with the `docs/different_libraries/rpa.md` decision.

### RC-2 Very outdated pinned versions in the GitHub Actions example
- **File:** docs/using_rf_in_ci_systems/ci/github-actions.md:94-105 (code block), :40, :44
- **Type:** outdated
- **Severity:** medium
- **Detail:** The example `requirements.txt` pins `robotframework==4.1.3` (RF 4, released 2021; current is RF 7.x) and `selenium==4.12`. The workflow uses `actions/checkout@v3` and `actions/setup-python@v4` (both superseded by v4/v5) and Python `3.10`. Also `runs-on: macos-latest` for a plain web-test example is an unusual and expensive default.
- **Suggested action:** Bump to `robotframework==7.x`, `actions/checkout@v4`, `actions/setup-python@v5`, a current Python, and consider `ubuntu-latest`. I did not change these since only the RoboCorp lines were in scope for code-block edits.

### RC-3 PyCharm run/debug screenshots still show the old Language Server plugin
- **File:** docs/getting_started/ide.mdx (`### PyCharm` run/debug section, and the two `pycharm_conf_*.png` images in the RobotCode tab)
- **Type:** misleading
- **Severity:** medium
- **Detail:** I retitled the section from "PyCharm with Robot Framework Language Server" to "PyCharm" and moved the debug-configuration steps under a RobotCode tab, but the referenced images (`pycharm_conf_current_suite.png`, `pycharm_conf_selected_test.png`, `pycharm_run_suite.gif`, `pycharm_run_selected.gif`) were captured with the Robocorp Language Server plugin. RobotCode for JetBrains provides native run/debug gutter actions, so the manual "Add a Debug Configuration" steps may no longer even be necessary.
- **Suggested action:** Re-capture the screenshots with the RobotCode JetBrains plugin and rewrite the steps to match its actual UI. I could not verify RobotCode's JetBrains run/debug UX from the docs alone, so I deliberately kept the existing steps rather than inventing new ones.

### RC-4 `/img/rflsp.png` is now an unreferenced asset
- **File:** static/img/rflsp.png (referenced formerly at docs/getting_started/ide.mdx:119)
- **Type:** outdated
- **Severity:** low
- **Detail:** The only reference to the Robot Framework Language Server screenshot was removed. The image file itself is outside my scope.
- **Suggested action:** Delete the image file.

### RC-5 No maintained Java Access Bridge library remains in the Java list
- **File:** docs/different_libraries/how_to_find_library.md (Java Specific UI Libraries)
- **Type:** question
- **Severity:** low
- **Detail:** Removing `RPA Framework JavaAccessBridge` leaves RemoteSwing Library, Swing Library and Eclipse Library. All three are Swing/SWT/Jython-era projects with little recent activity; none uses Java Access Bridge. I searched for a maintained community replacement and found none, so I removed rather than substituted.
- **Suggested action:** Decide whether the Java section needs a note that these options are legacy, and/or whether PlatynUI (native accessibility APIs, incl. Windows UI Automation) should be mentioned as the forward-looking option there too.

### RC-6 `docs/getting_started/rpa.md` broken relative image and an unfulfilled promise
- **File:** docs/getting_started/rpa.md:62 and :22
- **Type:** wrong
- **Severity:** medium
- **Detail:** (a) Line 62 is `![](vscode-robotcode.gif)` — a bare relative path with no alt text; there is no such file next to the doc, so the image is almost certainly broken in the built site. (b) Line 22 says "by this point, you should have run your first bot" — but this page never shows how to run a bot. That instruction almost certainly lived in an RCC quick-start that has already been dropped, leaving a dangling promise.
- **Suggested action:** Fix or remove the image reference (add alt text either way), and either add a vendor-neutral "run your first bot" snippet or reword the sentence. I left both alone: (a) is not a RoboCorp reference and fixing it needs knowledge of where the asset went, (b) would require writing new getting-started content.

### RC-7 Single-tab `<Tabs>` wrapper in getting_started/rpa.md
- **File:** docs/getting_started/rpa.md:57-64
- **Type:** question
- **Severity:** low
- **Detail:** The `<Tabs>` block contains exactly one `<TabItem>` (RobotCode) — presumably other tabs (Robocorp Code / RF Language Server) were removed earlier. A one-tab tab bar looks odd.
- **Suggested action:** Unwrap it into plain prose and drop the now-unused `Tabs`/`TabItem` imports. I left it because removing it would also require touching the imports and it is purely cosmetic.

### RC-8 PyCharm described as "free and open-source"
- **File:** docs/getting_started/ide.mdx:132 (original numbering)
- **Type:** wrong
- **Severity:** low
- **Detail:** "PyCharm is a free and open-source IDE for Python" is inaccurate — PyCharm Professional is commercial, and since 2025 JetBrains ships a unified PyCharm with a free tier rather than a separate "Community Edition". The page later tells readers to "install the free `PyCharm Community Edition` and not the `PyCharm Professional` version", which no longer matches the current download page.
- **Suggested action:** Reword to reflect the current PyCharm free/Pro model. Out of scope for a RoboCorp cleanup, so not changed.

## Notes

- Verification grep after the edits shows only two remaining hit groups in `docs/`: `docs/different_libraries/libraries.table.js` (out of scope, RC-1) and `docs/different_libraries/rpa.md` (deliberately deferred, see "Pages needing a bigger decision"). The two remaining matches in `docs/getting_started/rpa.md` are the generic phrase "Language Server Protocol", not the Robocorp product.
- No code-block whitespace was altered. The only code-block change is the deletion of the two `rpaframework-*` lines from the example `requirements.txt` in `github-actions.md`; no Robot Framework code blocks were touched.
- MDX structure preserved: `import` statements, `<Tabs>`/`<TabItem>`, `<iframe>` and `<Card>`/`<Section>` are intact. In `ide.mdx` the VS Code extensions `<Tabs>` was unwrapped (it would have had a single tab), but `Tabs`/`TabItem` are still used by the OS-install tabs and the PyCharm tabs, so the imports remain needed.
- `npm run build` was not run and git was not touched, as instructed. The Docusaurus broken-link checker was therefore not exercised — worth running before merging, especially if `docs/different_libraries/rpa.md` is later deleted.
- Files changed: `docs/getting_started/ide.mdx`, `docs/getting_started/rpa.md`, `docs/different_libraries/how_to_find_library.md`, `docs/using_rf_in_ci_systems/ci/github-actions.md`. `docs/different_libraries/rpa.md` was intentionally left unchanged.

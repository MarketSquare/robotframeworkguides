# Review: Examples

## Fixes applied
| File | Line | Before | After |
|---|---|---|---|
| docs/examples/project_structure.mdx | 42 | Some projects like to seperate the `libraries/` from the `resources/`. | Some projects like to separate the `libraries/` from the `resources/`. |
| docs/examples/project_structure.mdx | 94 | A project structure for a more complex project with a more test cases and keywords. | A project structure for a more complex project with more test cases and keywords. |

## Embedded code-example paths
Note: none of the six pages in scope use the `<iframe src="...code-gh-url=...">` embed pattern. They instead use `!!raw-loader!/code-examples/...` imports (webpack raw-loader) pointing at files under `website/static/code-examples/`, which is a different (site-local, not GitHub-repo) mechanism. Checked against `website/static/code-examples/` since that's what actually resolves at build time; also cross-checked against the top-level `code-examples/` folder mentioned in the task (which only contains `core`, `datadriver`, `extending_robot_framework`, `my_first_test`, `soap`, `standard_library`, `style-guide`, `xml` — none of the files referenced by these six pages live there, they live only under `website/static/code-examples/`).

| File | Referenced path | Exists in repo? |
|---|---|---|
| docs/examples/insurance.mdx | /code-examples/browser/insurance.robot | Yes (website/static/code-examples/browser/insurance.robot) |
| docs/examples/mfa_login.mdx | /code-examples/browser/mfa_login.robot | Yes (website/static/code-examples/browser/mfa_login.robot) |
| docs/examples/mfa_login.mdx | /code-examples/browser/totp.py | Yes (website/static/code-examples/browser/totp.py) |
| docs/examples/restfulbooker.mdx | /code-examples/requests/restful_booker.robot | Yes (website/static/code-examples/requests/restful_booker.robot) |
| docs/examples/todo.mdx | /code-examples/browser/ToDo.robot | Yes (website/static/code-examples/browser/ToDo.robot) |
| docs/examples/overview.mdx | (no direct code-example reference; renders `<ExampleGrid/>`) | N/A |

All five referenced example files resolve correctly. No broken embed paths found in this file scope.

## Findings (not fixed)
### EX-1 Restful Booker example tests are order-dependent
- **File:** docs/examples/restfulbooker.mdx:15 (embeds website/static/code-examples/requests/restful_booker.robot)
- **Type:** misleading
- **Severity:** medium
- **Detail:** `Delete Booking` relies on `${id}` set as a Suite Variable inside the previous test case `Create a Booking at Restful Booker`, and both tests rely on `${token}` set by the `Authenticate as Admin` Suite Setup. This means the three test cases must run in file order to pass — a pattern that contradicts the commonly recommended Robot Framework best practice of keeping test cases independent/self-contained. As a worked example for newcomers this could teach a bad habit.
- **Suggested action:** Either note explicitly in the prose that these tests are intentionally chained for demo brevity, or restructure the example (e.g. create the booking in a `Test Setup`/keyword local to each test) to make tests independent. (Out of scope for this agent to edit — the `.robot` file is not in the reviewed file set.)

### EX-2 GitLab CI snippet in Project Structure pins an EOL Python version
- **File:** docs/examples/project_structure.mdx:270 and :285 (`image: python:3.8`)
- **Type:** outdated
- **Severity:** low
- **Detail:** Python 3.8 reached end-of-life in October 2024. Using it as the pinned CI image in a "good practice" example is outdated advice.
- **Suggested action:** Update the sample `image:` tag to a currently supported Python version (e.g. `python:3.12`) or a floating tag like `python:3` if precision isn't the point of the snippet.

### EX-3 Plain-text "Bash"/"PowerShell" labels instead of Markdown headings
- **File:** docs/examples/project_structure.mdx:447, 453
- **Type:** question
- **Severity:** low
- **Detail:** The two OS-specific shell snippets under "Using PYTHONPATH environment variable" are introduced by bare text lines "Bash" and "PowerShell" rather than a heading (`####`) or bold text, inconsistent with the rest of the document's structure (e.g. "#### Run from shell", "#### Run from IDE"). This is a structural/markdown inconsistency, not a typo, so it was not changed per the fix-only-typos rule.
- **Suggested action:** Consider converting to `**Bash**` / `**PowerShell**` or a small heading for visual consistency with the rest of the page.

### EX-4 Inconsistent casing of `${HEADLESS}` value across examples
- **File:** docs/examples/insurance.mdx:16 (embedded insurance.robot: `${HEADLESS}    false`) vs. docs/examples/mfa_login.mdx:14 / docs/examples/todo.mdx:15 (embedded files use `${HEADLESS}    False`)
- **Type:** question
- **Severity:** low
- **Detail:** Robot Framework treats both `false` and `False` identically as a boolean-ish string, so this is not a functional bug, but the three sibling examples are inconsistent in style, which could look like a copy-paste slip to a reader comparing examples side by side.
- **Suggested action:** Harmonize casing (`False`) across all three `.robot` files for consistency. (Out of scope for this agent to edit — the `.robot` files are not in the reviewed file set.)

### EX-5 Demo/target sites all verified alive
- **File:** docs/examples/insurance.mdx, mfa_login.mdx, restfulbooker.mdx, todo.mdx
- **Type:** dead-demo-site (checked, not found dead)
- **Severity:** low
- **Detail:** Checked all four external demo targets referenced by these pages: `http://sampleapp.tricentis.com/` (Tricentis insurance demo, alive, redirects to `/101/`), `https://restful-booker.herokuapp.com/` (alive, still hosted on Heroku despite Heroku's 2022 free-dyno removal — presumably on a paid dyno), `https://todomvc.com/examples/react/dist/` (alive), `https://seleniumbase.io/realworld/login` (alive, MFA/TOTP fields present). No dead links found; recorded here only for completeness since the task asked to check.
- **Suggested action:** None needed now; worth a periodic re-check since Heroku-hosted demos are historically at risk of disappearing.

## Notes on content quality
These six pages are lightweight, mostly auto-generated wrappers around external `.robot`/`.py` files (via raw-loader) plus one solid, detailed `project_structure.mdx` guide. Prose was already largely clean — only two clear typos/grammar slips were found and fixed, both in `project_structure.mdx`. The main risk areas are in the embedded code files themselves (test-order dependency in the Restful Booker example, an EOL Python version in a CI snippet) rather than in the prose, but all referenced code-example files and external demo sites resolve correctly.

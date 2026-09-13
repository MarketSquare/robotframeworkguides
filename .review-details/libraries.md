# Review: Libraries

## Fixes applied
| File | Line | Before | After |
|---|---|---|---|
| docs/different_libraries/browser.md | 50 | `[Vehice Insurance](/docs/examples/insurance)` | `[Vehicle Insurance](/docs/examples/insurance)` |
| docs/different_libraries/appium.md | 9 | `...communicate with Android and iOS application similar to how Selenium WebDriver talks to web browser.` | `...communicate with Android and iOS applications similar to how Selenium WebDriver talks to a web browser.` |
| docs/different_libraries/appium.md | 10 | `It is supporting Python 3.7+ (since Appium Python Client doesn't support Python 2.7 anymore)` | `It supports Python 3.7+ (since Appium Python Client doesn't support Python 2.7 anymore)` |
| docs/different_libraries/appium.md | 30 | `you still need to setup an simulator/emulator or real device` | `you still need to set up a simulator/emulator or real device` |
| docs/different_libraries/appium.md | 30 | `those steps better explained in` | `those steps are better explained in` |

## Findings (not fixed)

### LIB-1 Browser Library Python version requirement is outdated
- **File:** docs/different_libraries/browser.md:15
- **Type:** outdated
- **Severity:** medium
- **Detail:** The page states "Only Python 3.7 or newer is supported." I checked the current official Robot Framework Browser docs (robotframework-browser.org / GitHub README), which now state "only Python 3.10 or newer is supported."
- **Suggested action:** Update the minimum Python version to 3.10 (or whatever the current README states at time of the actual content fix).

### LIB-2 Browser Library installation instructions omit the current recommended "batteries" install path
- **File:** docs/different_libraries/browser.md:13-47
- **Type:** outdated
- **Severity:** medium
- **Detail:** The current official docs recommend `pip install "robotframework-browser[bb]"` followed by `rfbrowser install`, which bundles Node.js binaries and avoids a separate Node.js installation entirely. The guide only documents the older path (manually install Node.js, `pip install robotframework-browser`, `rfbrowser init`). Both paths currently work, but the simpler "Browser Batteries" option is the one now promoted first in official docs.
- **Suggested action:** Add the `[bb]` batteries install as the recommended/primary option, keep the manual Node.js path as an alternative for people who want their own Node toolchain.

### LIB-3 Browser Library sample node/npm version output is stale
- **File:** docs/different_libraries/browser.md:31-36
- **Type:** outdated
- **Severity:** low
- **Detail:** The shown example output (`node --version` → v18.12.0, `npm --version` → 8.19.2) reflects a Node.js version that is now end-of-life. Current official docs reference Node 22/24/26 LTS as supported versions.
- **Suggested action:** Refresh the example version numbers or make the snippet version-agnostic (e.g., just show the commands without hard-coded version numbers).

### LIB-4 `rfbrowser init` vs `rfbrowser install`
- **File:** docs/different_libraries/browser.md:20, 41
- **Type:** outdated
- **Severity:** low
- **Detail:** `rfbrowser init` is still valid for the classic (non-batteries) Node.js-based install path per current docs, so this is not wrong, but it is worth noting the newer `[bb]` batteries flow uses `rfbrowser install` instead (see LIB-2). If LIB-2 is addressed, this command name needs to stay in sync with whichever install path is documented.
- **Suggested action:** No standalone fix needed if LIB-2 is implemented; otherwise leave as is since `rfbrowser init` remains functional for the manual Node.js path.

### LIB-5 RequestsLibrary points to the old, transferred repo for "Python Requests Library"
- **File:** docs/different_libraries/requests.md:7
- **Type:** outdated
- **Severity:** low
- **Detail:** The link `https://github.com/kennethreitz/requests` points to Kenneth Reitz's original repo. The `requests` project has since been transferred to the Python Software Foundation and now lives at `https://github.com/psf/requests`. GitHub repo transfers usually keep old URLs redirecting, so the link likely still works, but it no longer reflects the canonical/current location.
- **Suggested action:** Update the link to `https://github.com/psf/requests` (per the file-editing rules for this task, I did not change the URL myself — flagging only).

### LIB-6 AppiumLibrary — worth double-checking maintenance status framing
- **File:** docs/different_libraries/appium.md:8
- **Type:** question
- **Severity:** low
- **Detail:** The library is hosted at a community fork (`serhatbolsu/robotframework-appiumlibrary`) rather than the original `robotframework/AppiumLibrary` org. I verified via PyPI/web search that this fork is actively maintained (latest release 3.2.1, Dec 2025), so the current content is accurate and not misleading — just flagging for awareness since "fork of an official-sounding project" is often a red flag worth a second look during future reviews.
- **Suggested action:** None required now; re-verify periodically that this fork remains the actively maintained one.

### LIB-7 Overview page has almost no prose to review
- **File:** docs/different_libraries/overview.mdx
- **Type:** missing-content
- **Severity:** low
- **Detail:** The overview page is just frontmatter + an import + a `<LibraryGrid/>` component, with no introductory text explaining what the different-libraries section covers or how to choose between libraries (e.g., Browser vs. SeleniumLibrary for web, AppiumLibrary for mobile, DatabaseLibrary/RequestsLibrary for backend testing). This is a content-scope observation, not a bug.
- **Suggested action:** Consider adding a short paragraph of guidance/decision-help text above the grid (out of scope for this typo/grammar pass).

### LIB-8 Kingbase driver reference has no link and unclear name
- **File:** docs/different_libraries/database.md:98
- **Type:** question
- **Severity:** low
- **Detail:** The last bullet ("Kingbase / ksycopg2") has no hyperlink, unlike every other entry in that list. I did not find independent confirmation of the package name "ksycopg2" being a widely-documented PyPI package; it may be a lesser-known/regional (Chinese Kingbase RDBMS) driver. Since library/package names must not be "corrected" per the task rules, I'm flagging this only for a maintainer to verify the name and add a source link.
- **Suggested action:** Verify the correct package name and add a link consistent with the other entries in the compatibility list.

## Notes on content quality
These pages are generally accurate and reasonably well maintained — DatabaseLibrary and SeleniumLibrary content in particular reflects current, correct install instructions and are actively maintained upstream. The Browser Library page is the one page that has meaningfully drifted from the library's current official installation guidance (Python version floor, the newer "batteries" install flow, and stale Node.js version examples). Overall polish is light — most files are short and utilitarian (install command + one example), so grammar issues were minor and confined mainly to appium.md.

# Review: Getting Started & Landing Pages

## Fixes applied
| File | Line | Before | After |
|---|---|---|---|
| docs/index.mdx | 130 | `An vehicle insurance calculator web app...` | `A vehicle insurance calculator web app...` |
| docs/index.mdx | 168 | `How to extend Robot Framwork and unleash...` | `How to extend Robot Framework and unleash...` |
| docs/getting_started/how_to_write_rf.mdx | 31 | `{/* Ìf more content is added... */}` | `{/* If more content is added... */}` |
| docs/getting_started/how_to_write_rf.mdx | 43 | `...number of steps a testcase can have...` | `...number of steps a test case can have...` |
| docs/getting_started/testing.mdx | 203, 233, 256 | `We recommend to have a folder on your drive...` | `We recommend having a folder on your drive...` |
| docs/getting_started/testing.mdx | 106 | `Install a Python 3.10.6` | `Install Python 3.10.6` |
| docs/getting_started/testing.mdx | 352 | `Poetry will save the virtual enviromentson in the .poetry/envs folder.` | `Poetry will save the virtual environments in the .poetry/envs folder.` |
| docs/about/about_us.md | 21 | `...were very helpful and always open in by browser while working.` | `...were very helpful and always open in my browser while working.` |
| docs/about/about_us.md | 26-27 | `Some of the question were repeating.` / `"Which IDE shall I used?"` | `Some of the questions were repeating.` / `"Which IDE shall I use?"` |
| docs/about/contribute.md | 49 | `Folders will added to the sidebar automatically.` | `Folders will be added to the sidebar automatically.` |
| docs/about/contribute.md | 62 | `They will be automatically included in the built and will be accessible...` | `They will be automatically included in the build and will be accessible...` |

## Findings (not fixed)

### GS-1 Staging iframe URL in how_to_write_rf.mdx
- **File:** docs/getting_started/how_to_write_rf.mdx:87
- **Type:** question
- **Severity:** medium
- **Detail:** The "Everything together" section embeds `<iframe src="https://robotframework.surge.sh/embed/?code-gh-url=...">`. `surge.sh` is a personal/temporary static-hosting service, which looks like a staging or throwaway URL rather than a permanent production endpoint. Per instructions this is an intentional, uncommitted change by the repo owner and was left untouched.
- **Suggested action:** Confirm with the repo owner whether this surge.sh URL is meant to be temporary (for review) or is intended to be replaced with a permanent, owned domain before merging.

### GS-2 Outdated / placeholder Robot Framework version in install instructions
- **File:** docs/getting_started/testing.mdx:196, 218, 248, 288
- **Type:** outdated
- **Severity:** medium
- **Detail:** Expected output after `pip install robotframework` is shown as `Robot Framework 5.x.y (Python 3.x.y)`. RF 7.x is current (per task brief), so this placeholder/version reference is stale and could confuse a beginner into thinking 5.x is the latest/expected version.
- **Suggested action:** Update the placeholder to `Robot Framework 7.x.y (Python 3.x.y)` or phrase it version-agnostically (e.g. "Robot Framework <version> (Python <version>)").

### GS-3 Pinned Python version is outdated
- **File:** docs/getting_started/testing.mdx:106, 109, 112, 115, 265, 268, 274
- **Type:** outdated
- **Severity:** low
- **Detail:** The macOS pyenv instructions pin to `Python 3.10.6`, which is an old patch/minor release. Current supported Python versions for RF 7.x go well beyond 3.10.
- **Suggested action:** Update the example to a currently supported Python version (e.g. 3.12.x) or phrase instructions generically ("Install Python 3.x, e.g. the latest 3.12 release").

### GS-4 Link to third-party "Robot Framework Cookbook" of uncertain maintenance status
- **File:** docs/about/about_us.md:48
- **Type:** question
- **Severity:** low
- **Detail:** Links to `https://github.com/adrianyorke/robotframework-cookbook/`, a personal GitHub repo. It was not verified live (out of scope to fetch external URLs), but personal/individual-maintained repos referenced from an official-looking guide carry a risk of going stale, being renamed, or abandoned without anyone noticing.
- **Suggested action:** Periodically verify this link resolves and the repo is still maintained; consider mirroring key recipes in the guide itself if the external repo goes stale.

### GS-5 Front-matter example front-matter block doesn't match the file it appears in
- **File:** docs/about/contribute.md:41-47 vs. docs/about/contribute.md:1-5
- **Type:** structure
- **Severity:** low
- **Detail:** The doc explains front matter attributes using an example block with `sidebar_position: 2`, but the contribute.md file itself uses `sidebar_position: 100`. This is a minor inconsistency that could mildly confuse a reader trying to map the example to the actual file.
- **Suggested action:** Either note that the example values are arbitrary/illustrative, or align the example with the actual sidebar_position used on the page.

### GS-6 RPA is treated as a first-class parallel path without prerequisite guidance
- **File:** docs/index.mdx:49-54, 106-111
- **Type:** structure
- **Severity:** low
- **Detail:** The landing page presents "Test Automation" and "RPA" as two equally-weighted, independent starting points for a total beginner, but the rest of the "Getting Started" flow (testing.mdx, how_to_write_rf.mdx) is written entirely from a testing-first perspective (e.g. "we will primarily focus on testing... The same principles also apply when discussing RPA Tasks" in how_to_write_rf.mdx:21). A newcomer clicking "RPA" from the landing page may not realize they should still read the testing-oriented "Your First Code" page for fundamentals.
- **Suggested action:** Consider adding a short note on the RPA landing/card pointing back to "Your First Code" as a shared prerequisite, or clarify the relationship between the two tracks.

## Notes on content quality
Overall these pages are in decent shape: prose is clear and beginner-friendly, and all internal cross-references checked resolve correctly. The main weaknesses are a handful of small typos/grammar slips (now fixed) and stale version pins (Python 3.10.6, RF "5.x.y") that make the getting-started guide look unmaintained even though the actual instructions (pip install, venv, poetry) remain functionally correct for current Robot Framework releases.

# Audit: start-here/ + about/

**Scope:** 13 files, 1362 lines —
`docs/010-start-here/10-what-is-robot-framework.mdx` (171), `docs/010-start-here/20-install.mdx` (313),
`docs/010-start-here/30-rpa-with-robot-framework.mdx` (62), `docs/010-start-here/50-your-first-suite.mdx` (99),
`docs/010-start-here/60-run-and-read-results.mdx` (129), `docs/010-start-here/70-learning-resources.mdx` (64),
`docs/010-start-here/40-editors/index.mdx` (63), `docs/010-start-here/40-editors/10-vscode.mdx` (122), `docs/010-start-here/40-editors/20-pycharm.mdx` (88),
`docs/010-start-here/40-editors/_category_.json` (3); `docs/100-about/10-about_us.md` (58),
`docs/100-about/20-contribute.md` (187), `docs/100-about/_category_.json` (3).
**Date:** 2026-09-13 · RF 7.4.2 (Python 3.12.8, macOS) · read-only audit, nothing under `website/` was touched

## Summary

The two newest pages hold up completely. `run-and-read-results.mdx` I re-executed line by line —
console output, failure text, exit codes 0/1/252 — and every claim matched byte for byte.
`what-is-robot-framework.mdx` is accurate too (its RF-3.1-added-RPA claim, the Python 3.8 floor and
the runnable `RETURN` example all check out), with one overreaching sentence.

The problem is concentrated in **`docs/010-start-here/20-install.mdx`**, the page a first-time reader hits second. Its
virtual-environment instructions do not work: the documented way to leave a venv on
Linux/macOS (`source .venv/bin/deactivate`) fails with *No such file or directory* — I ran it —
and the Windows equivalents point at a directory (`venv\`) that the preceding command never
created, plus a `deactivate.ps1` that CPython does not ship. The macOS tab pastes the **Linux**
Homebrew prefix and writes pyenv's init into `~/.bashrc` on a zsh-default OS. On Debian/Ubuntu the
Linux path is missing `python3-venv` and runs headlong into PEP 668. Separately, python.org now
documents the Windows installer this page uses as **deprecated since 3.14**.

`docs/010-start-here/40-editors/20-pycharm.mdx` is worse than **IDE-1** recorded: jetbrains.com/pycharm/download/ no longer
offers a Community Edition at all, so the instruction "install the free `PyCharm Community
Edition`" cannot be followed, not merely mis-phrased. `docs/100-about/` is in good shape; its one recorded
worry (**GS-4**) is refuted.

## 🔴 High — instructions that fail or claims that are wrong

| ID | File:line | Finding | Evidence | Suggested fix |
|---|---|---|---|---|
| **SH-1** | `docs/010-start-here/20-install.mdx:255`, `:295` | "The virtual environment can be deactivated by typing `source .venv/bin/deactivate`" — there is no such file. The command fails for every Linux and macOS reader. | Executed: `python -m venv .venv; source .venv/bin/activate && source .venv/bin/deactivate` → `bash: .venv/bin/deactivate: No such file or directory`, rc=1. `ls .venv/bin` shows only `activate`, `activate.csh`, `activate.fish`, `Activate.ps1`. `deactivate` is a *shell function* defined at `venv/scripts/common/activate:4` (`deactivate () {`). | Replace both with just `deactivate`. |
| **SH-2** | `docs/010-start-here/20-install.mdx:226`, `:230-231` | Windows deactivation is wrong twice over. (a) The tab creates `.venv` but then says `venv\Scripts\deactivate.bat` / `venv\Scripts\activate.ps1` — a directory that does not exist. (b) `deactivate.ps1` does not exist in any CPython venv; PowerShell's `deactivate` is a function. | CPython 3.12.8 `venv/scripts/common/` ships only `activate` and `Activate.ps1`; `Activate.ps1:73` = `function global:deactivate ([switch]$NonDestructive) {`. The `nt` script dir ships `activate.bat` + `deactivate.bat` only. | `.venv\Scripts\deactivate.bat`; for PowerShell: activate `.venv\Scripts\Activate.ps1`, deactivate with bare `deactivate`. |
| **SH-3** | `docs/010-start-here/20-install.mdx:86-87` (and `:99-102`) | The **MacOs** tab tells macOS users to run `eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"` — that is the **Linux** Homebrew prefix. It then appends pyenv's init to `~/.profile` and `~/.bashrc`, which macOS's default zsh never reads. A reader following the tab verbatim gets "no such file or directory" and, if they skip past that, a pyenv that is silently not initialised in new shells. | docs.brew.sh/Installation: "default prefix (**/opt/homebrew for Apple Silicon, /usr/local for macOS Intel** and /home/linuxbrew/.linuxbrew **for Linux**)". On this machine `which brew` → `/opt/homebrew/bin/brew`. macOS default login shell has been zsh since 10.15. | Use the prefix Homebrew prints after install (or `/opt/homebrew`), and write to `~/.zprofile`/`~/.zshrc`. See also SH-11 — the whole pyenv block is due for replacement. |
| **SH-4** | `docs/010-start-here/20-install.mdx:67-71` + `:181-195` + `:244` | The Linux path is incomplete in two ways that both end in a hard error on today's Debian/Ubuntu. (a) `sudo apt install python3 python3-pip` omits `python3-venv`, so the later `python -m venv .venv` aborts with the "ensurepip is not available" message. (b) "Install Robot Framework globally" → `pip install robotframework` is refused on Debian 12 / Ubuntu 23.04+ with `error: externally-managed-environment`. | pip 24.3.1 source: `pip/_internal/utils/misc.py:605` reads `os.path.join(sysconfig.get_path("stdlib"), "EXTERNALLY-MANAGED")` and raises `ExternallyManagedEnvironment` (`exceptions.py:667`, reference `externally-managed-environment`, per PEP 668); Debian/Ubuntu ship that marker. **Caveat:** I could not execute this — the audit box is macOS, and pip deliberately skips the check inside a venv, so my attempt to plant the marker in a venv did not reproduce it (install succeeded, as designed). The pip code path and the Debian policy are the evidence, not a run. | Add `python3-venv` to the apt line; add a note that on Debian/Ubuntu the global install is blocked by design and the venv route is the only one that works. |

## 🟠 Medium — outdated or misleading

| ID | File:line | Finding | Evidence | Suggested fix |
|---|---|---|---|---|
| **SH-5** | `docs/010-start-here/20-install.mdx:45-58` | The Windows tab is built on the python.org **full installer** and its `Add Python 3.X to PATH` checkbox. That installer is now deprecated upstream; the checkbox label also changed years ago. | docs.python.org/3/using/windows.html §4.11 is titled "**The full installer (deprecated)**" and states: "Deprecated since version 3.14: This installer is deprecated since 3.14 and will not be produced for Python 3.16 or later. See Python install manager for the modern installer." Fetched 2026-09-13, HTTP 200. | Move the Windows tab to the Python install manager (`py install`), or at minimum note that the full installer is on its way out. |
| **SH-6** | `docs/010-start-here/30-rpa-with-robot-framework.mdx:60` (and `:35`) | The "Where to go next" block *recommends* "[RPA libraries](/docs/libraries/rpa-framework) — the RPA Framework library set for files, Excel, email, browsers and desktop apps". That is a surviving RoboCorp endorsement inside `docs/010-start-here/`, written **during** the restructure — the DOCS_REVIEW inventory (§3.3) only records the older in-body link. | `docs/040-libraries/30-rpa-framework.md` is still the untouched vendor page: "Sponsored by [Robocorp]", "Optimized for Robocorp [Control Room] and [Developer Tools]", five `robocorp.com` links. Line 60's descriptive text is new. | Whatever §3.3 decides for the target page, line 60's blurb must not survive as a recommendation; point at `/docs/libraries/how-to-choose` instead. |
| **SH-7** | `docs/100-about/20-contribute.md:103-111` | The page teaches contributors which frontmatter to write, and documents **3 of the 8 fields the project actually uses**. It shows `sidebar_position`, `sidebar_label`, `title` — and omits `description`, `tags`, `content_type`, `status`, `applicable_versions`, the very taxonomy this same page's Diátaxis table (lines 50-55) presupposes. A contributor who follows it produces a page that does not match any of the other 60. | Scripted scan of all 61 docs pages: 60 carry `description`, `tags`, `content_type`, `status` **and** `applicable_versions` (the sole exception is `docs/040-libraries/30-rpa-framework.md`, which is pending the §3.3 decision). | Extend the example block to the full set, with a one-line gloss for each; keep `content_type` next to the Diátaxis table so the link is obvious. (The `sidebar_position: 2` vs the file's own `100` is the already-recorded **GS-5**.) |
| **SH-8** | `docs/010-start-here/10-what-is-robot-framework.mdx:93` | "Two spaces is the minimum separator … **Every example on this site uses four.**" This is not true, and the counterexample is on the next page in the reading order. | Scripted scan of every ```robotframework fence in `docs/`: **71 lines** use a 2–3 space separator, including `docs/010-start-here/50-your-first-suite.mdx:53` and `:62` (`Generate Random String  10`, two spaces), `docs/030-building-a-project/10-project-structure.mdx` (~20 `Resource  …` lines) and `docs/020-authoring/30-variables.mdx:229-251`. | Either soften to "Most examples on this site use four", or fix the offenders. The latter is a bigger job than it looks — whitespace edits in RF code blocks are exactly the thing the review process forbids doing casually. |
| **SH-9** | `docs/010-start-here/40-editors/20-pycharm.mdx:37` (and `:21`) | **Confirms and escalates IDE-1 #1.** "Make sure to install the free `PyCharm Community Edition` and not the `PyCharm Professional` version" is not merely an imprecise licence statement — it is an instruction that can no longer be carried out. | Fetched jetbrains.com/pycharm/download/ (HTTP 200, 2026-09-13): the page text is "Download **PyCharm Professional** for your operating system: Windows, macOS, Linux." The string "Community Edition" occurs **0 times** on it. Line 21's "PyCharm is a free and open-source IDE for Python" is false for the product now shipped. | Rewrite both lines against the current unified PyCharm and its free tier. |
| **SH-10** | `docs/010-start-here/40-editors/20-pycharm.mdx:25`, `:60-67` | **Confirms IDE-1 #5 with numbers.** "Hyper RobotFramework Support" is presented as an equal tab next to RobotCode, three lines under a tip saying to install only one — and it is effectively dormant. | JetBrains Marketplace API: plugin 16382 latest = **0.1.18, released 2024-09-14**, no upper compatibility bound declared. Plugin 26216 (RobotCode) latest = **2.7.0, released 2026-07-15**, `since 253.0 until 271.*`. | Drop the second tab, or demote it to a sentence that names the trade-off explicitly. |

## 🟡 Low — cosmetic / consistency

| ID | File:line | Finding | Evidence | Suggested fix |
|---|---|---|---|---|
| **SH-11** | `docs/010-start-here/20-install.mdx:200`, `:222`, `:252`, `:292` | **Confirms GS-2.** Expected output shown as `Robot Framework 5.x.y (Python 3.x.y)`. Two errors, not one: the version, and the missing platform suffix. | Ran `robot --version` → `Robot Framework 7.4.2 (Python 3.12.8 on darwin)`. PyPI stable is 7.4.2 (7.5rc1 in pre-release). | `Robot Framework 7.x.y (Python 3.x.y on <platform>)`. |
| **SH-12** | `docs/010-start-here/20-install.mdx:110-119`, `:269-279` | **Confirms GS-3**, now urgent. Pins `pyenv install 3.10.6`. | endoflife.date/python: 3.10 **EOL 2026-10-31** — seven weeks out; latest 3.10 patch is 3.10.21, the pinned 3.10.6 is from Aug 2022. Current Python is 3.14.7. | Per DOCS_REVIEW §8 this block is to be replaced by `uv python install` rather than renumbered. |
| **SH-13** | `docs/010-start-here/20-install.mdx:205` and `:259` | Two `<TabItem>`s in the same `<Tabs>` both carry `default` (`Windows` and `MacOS`). Not an error — silently ignored. | `node_modules/@docusaurus/theme-common/lib/utils/tabsUtils.js:78`: `tabValues.find((tabValue) => tabValue.default) ?? tabValues[0]` — first wins, so MacOS's `default` is dead markup. | Remove the second `default`. |
| **SH-14** | `docs/010-start-here/20-install.mdx:182-195` | `<Tabs>` wrapping exactly one `<TabItem>` ("Global") — renders as a pointless single tab. Same shape as the already-recorded **RC-7**. | File read. | Drop the wrapper. |
| **SH-15** | `docs/010-start-here/50-your-first-suite.mdx:90` | **Confirms DOCS_REVIEW open decision #3.** The lone embed pointing at `robotframework.surge.sh`; the other **14** embeds in `docs/` use `robotframework.org`. | `grep -c` over `docs/`: 14 × `robotframework.org/embed`, 1 × `robotframework.surge.sh/embed`. Both hosts fetched with the page's full `code-gh-url`: HTTP 200, ~181 KB, `<title>Robot Framework Playground</title>` — **both work**, so this is purely an inconsistency. `code-examples/my_first_test/` exists and contains `MyFirstTest.robot` + `config.json`. | Pick one host. |
| **SH-16** | `docs/010-start-here/50-your-first-suite.mdx:99-100` | Two `TODO` notes left in the shipped page ("review newly added indentation text", "add page on front page between RPA and IDE"). Invisible to readers (MDX comment), but they are stale — the second describes a navigation change the restructure has since overtaken. | File read. | Resolve or delete. |
| **SH-17** | `docs/010-start-here/40-editors/10-vscode.mdx:92-93` | "Check out this extended tutorial about RobotCode" — the embedded video is *RoboCon 2024 Tutorial — Maximizing Efficiency with RobotCode **CLI Tools***, a command-line talk, on a page about setting up the editor. | YouTube oEmbed for `7Uad_250YuI`: title as quoted, channel "Robot Framework". Video is live. | Re-label it honestly, or move it to `docs/050-execution/10-command-line.mdx`. |
| **SH-18** | `docs/010-start-here/40-editors/10-vscode.mdx:58`, `:67` | Sample package filenames `code_1.65.2-1646927742_amd64.deb` / `code-1.65.2-1646927812.el7.x86_64.rpm` — VS Code 1.65 is March 2022. | File read. | Use a `<version>` placeholder rather than a frozen build number. |
| **SH-19** | `docs/010-start-here/40-editors/index.mdx:40` | PyCharm card tagline "The Python IDE for Professional Developers" — JetBrains retired that line. | jetbrains.com/pycharm/download/ `<title>`: "Download PyCharm: The Python IDE for **data science and web development** by JetBrains". | Update the blurb. |
| **SH-20** | `docs/010-start-here/40-editors/20-pycharm.mdx:31`, `:35` | **Confirms IDE-1 #4.** Both links are version-pinned to PyCharm **2021.3** help. They resolve (HTTP 200) but document a five-year-old IDE. | Fetched: `/help/pycharm/2021.3/installation-guide.html` → 200; `/help/pycharm/latest/installation-guide.html` → 200, redirecting to the unversioned `/help/pycharm/installation-guide.html`. | Use the unversioned URL. |
| **SH-21** | `docs/100-about/20-contribute.md:20-30` vs `:167-187` | The Quickstart list and the "Updating Documentation" section give the same `npm install` → dev server → `npm run build` → `npm run serve` → commit → push sequence twice, in near-identical wording. | File read. | Keep one; make the other a cross-reference. |
| **SH-22** | `docs/100-about/20-contribute.md:23` | No Node version prerequisite is stated, though the project declares one. | `website/package.json`: `"engines": {"node": ">=20.0"}`; site runs Docusaurus `^3.10.2`. Local Node is v22.20.0. | Name the minimum Node version before `npm install`. |
| **SH-23** | `docs/100-about/10-about_us.md` (whole file) | The only page in scope with no "Where to go next" block — every other page in `docs/010-start-here/` and `docs/100-about/20-contribute.md`'s own EPPO rule (lines 73-86) require one. It also shifts into first person mid-page ("When I started using Robot Framework") under a "Who **we** are" heading. | File read; compared against all 12 sibling pages. | Add the closing block; settle on one voice. |
| **SH-24** | `docs/010-start-here/` sidebar order | `rpa-with-robot-framework` (`sidebar_position: 2`) and the `editors/` category (`position: 3`) sit **between** `install` (1) and `your-first-suite` (4), while `docs/010-start-here/10-what-is-robot-framework.mdx:110-112` tells the test-automation reader the path is "Install → Writing your first code → Running and reading results". The stated path and the rendered order disagree. | Frontmatter of all seven pages + `docs/010-start-here/40-editors/_category_.json`. Both files read. | Either move the RPA branch page to the end of the section, or have the what-is page name the editors step too. |
| **SH-25** | `docs/010-start-here/40-editors/10-vscode.mdx:33` | `code.visualstudio.com/docs/setup/setup-overview` redirects to `/docs/getstarted/overview`. Cosmetic only. | `curl -L`: 200, final URL `https://code.visualstudio.com/docs/getstarted/overview`. | Link the final URL. |

## External links checked

All 34 distinct external URLs in scope, `curl -sL` with a desktop Chrome UA, 2026-09-13.

| URL | Status | Verdict |
|---|---|---|
| brew.sh/ | 200 | OK |
| code.visualstudio.com/ | 200 | OK |
| code.visualstudio.com/docs/setup/setup-overview | 200 → `/docs/getstarted/overview` | Redirect (SH-25) |
| code.visualstudio.com/download | 200 | OK |
| docs.astral.sh/uv/ | 200 | OK |
| docusaurus.io/ | 200 | OK |
| docusaurus.io/docs/installation#running-the-development-server | 200 | OK |
| forum.robotframework.org/ | 200 | OK |
| github.com/adrianyorke/robotframework-cookbook/ | 200 | OK — **alive**, see refutation of GS-4 |
| github.com/MarketSquare/robotframeworkguides (+ /blob/main/website/sidebars.js, /tree/main/website/docs, /tree/main/website/static) | 200 ×4 | OK |
| github.com/pyenv/pyenv | 200 | OK (content advice is SH-12, not the link) |
| github.com/robotframework/robotframework | 200 | OK |
| plugins.jetbrains.com/plugin/16382-hyper-robotframework-support | 200 | Live but stale plugin — SH-10 |
| plugins.jetbrains.com/plugin/26216-robotcode--robot-framework-support | 200 | OK, actively released |
| raw.githubusercontent.com/Homebrew/install/HEAD/install.sh | 200 | OK |
| robotcode.io | 200 | OK |
| robotframework.org | 200 | OK |
| robotframework.org/foundation/ | 200 | OK |
| robotframework.org/robotframework-RFCP-syllabus | 200 → trailing slash | OK — served Docusaurus page titled "RFCP Syllabus" |
| robotframework.org/robotframework/#standard-libraries | 200, anchor present | OK — `id="standard-libraries"` found in the returned HTML |
| robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html (+ 3 deep anchors) | 200 | OK |
| robotframework.surge.sh/embed/?code-gh-url=… | 200, 181 KB, Playground page | Works — but inconsistent, SH-15 |
| robotframework.org/embed/?code-gh-url=… (same query, control test) | 200, 181 KB | Works — the SPA caveat did not bite here |
| slack.robotframework.org/ | **403** after redirect to `robotframework.slack.com/join/shared_invite/zt-3nglcwxkl-…` | **Not dead** — Slack blocks non-browser clients on invite URLs. Could not verify the invite's validity automatically. |
| testautomationu.applitools.com/robot-framework-tutorial/ | 200 | OK |
| wiki.python.org/moin/BeginnersGuide/Download | 200 | OK |
| www.jetbrains.com/help/pycharm/2021.3/installation-guide.html (+ #standalone) | 200 | Live but version-pinned — SH-20 |
| www.jetbrains.com/pycharm/ | 200 | OK |
| www.jetbrains.com/toolbox-app/ | 200 | OK |
| www.python.org/downloads/ | 200 | OK |
| youtube.com/@RobotFrameworkTutorials | 200 | OK |
| youtube embed `1jdjogCnsDk` | oEmbed OK | "Robot Framework Tutorial Part 3 - How To Install Robot Framework" (Robot Framework Tutorials) |
| youtube embed `7Uad_250YuI` | oEmbed OK | "RoboCon 2024 Tutorial - Maximizing Efficiency with RobotCode CLI Tools" — title/claim mismatch, SH-17 |
| youtube embed `Kve1luX1rOQ` | oEmbed OK | "Introduction to Robot Framework" (Test Automation U) |
| youtube embed `srgZ3eQ6erw` | oEmbed OK | "Robot Framework Tutorial Part 4 - Install And Configure Pycharm" |
| playlist `PLSK6YK5OGX1AuQy0tbvdKBV9mrKi46kKH` | oEmbed OK | Actual title **"RF beginners tutorial"**, channel `@RobotFrameworkChannel` — the page calls it "Official Robot Framework Tutorial" |
| playlists `PL4GZKvvcjS3u9FP3F9zW4ZbZB8pti2k37`, `…sRKidOUNVQSR3aq7TEQglp`, `…vAPWLqWbKZogkL5cD71yrT` | oEmbed OK | Titles match the page text exactly |

**Internal links:** all 21 distinct `/docs/...` targets used in scope resolve to an existing file, and
both deep anchors are real (`docs/030-building-a-project/70-style-guide.md:672` `## Horizontal Spacing`;
`docs/050-execution/10-command-line.mdx:175` `## Control the exit code for CI`). All 18 referenced images exist
under `static/`.

## Confirmed / refuted existing findings

| ID | Outcome | Fresh evidence |
|---|---|---|
| **GS-2** (RF 5.x sample output) | **Confirmed** — 4 occurrences, now at `docs/010-start-here/20-install.mdx:200,222,252,292`. Also incomplete: real output carries the platform. | `robot --version` → `Robot Framework 7.4.2 (Python 3.12.8 on darwin)` |
| **GS-3** (pyenv pins 3.10.6) | **Confirmed, and now time-critical** | Python 3.10 EOL **2026-10-31**; latest 3.10 patch 3.10.21; current Python 3.14.7 |
| **GS-4** (about_us cookbook link = bitrot risk) | **Refuted** | GitHub API: `adrianyorke/robotframework-cookbook`, pushed **2026-01-03**, `archived: false`, 248 stars; URL 200. It is a maintained repo, not rot. The governance question (a personal repo linked from an org site) stands; the technical risk does not. |
| **GS-5** (`docs/100-about/20-contribute.md` frontmatter example `sidebar_position: 2` vs the file's `100`) | **Confirmed** — still at `docs/100-about/20-contribute.md:106-111`. Subsumed by the larger SH-7. | File read |
| **GS-6** (learning-resources: filename vs. videos-only content) | **Confirmed unchanged** — `title: Videos and Tutorials`, `sidebar_label: Videos`, three video sections, no RFCP/Manual signpost body (only two links in "Where to go next"). Still the open decision DOCS_REVIEW describes. | File read |
| **IDE-1 #1** (PyCharm licence claim) | **Confirmed and escalated** → SH-9 | Download page offers only "PyCharm Professional"; "Community Edition" appears 0 times |
| **IDE-1 #4** (2021.3 help links) | **Confirmed** → SH-20 | Both 2021.3 URLs still in file; `/latest/` resolves fine as a replacement |
| **IDE-1 #5** (Hyper plugin as equal peer) | **Confirmed with data** → SH-10 | Marketplace: 0.1.18 / 2024-09-14 vs RobotCode 2.7.0 / 2026-07-15 |
| **RC-6b** ("by this point, you should have run your first bot") | **Confirmed** — still at `docs/010-start-here/30-rpa-with-robot-framework.mdx:29`, and the page still never shows how to start one. Note the restructure gave the sentence a fix for free: `docs/010-start-here/60-run-and-read-results.mdx` now exists and could simply be linked. | File read |
| **RC-7** (single-TabItem `<Tabs>`) | **Same defect present in scope** → SH-14 (`docs/010-start-here/20-install.mdx:182-195`) | File read |
| **Open decision #3** (surge.sh embed) | **Confirmed, and both hosts work** → SH-15 | Both fetched at 200 with identical Playground payload |
| **RoboCorp sweep** | One survivor in scope, plus one *new* one → SH-6 | `docs/010-start-here/30-rpa-with-robot-framework.mdx:35` (recorded) and `:60` (not recorded) |

## Verified as correct (no action)

Worth recording, since these were the likeliest places to find drift:

- **`docs/010-start-here/60-run-and-read-results.mdx` — fully reproduced.** Ran the pass example (rc=0), the `Hallo`
  failure (console output matched the page character-for-character, including
  `Greeting Is Correct … | FAIL |` / `Hello != Hallo` / `1 test, 0 passed, 1 failed`), rc=1 for one
  failure, and rc=**252** for both an invalid option and a missing file. The exit-code table
  (0 / 1–249 / 250 / 252) is right.
- **`docs/010-start-here/10-what-is-robot-framework.mdx`** — the `RETURN`/`Set Variable` example runs clean on RF 7.4.2
  (rc=0); "current 7.x releases require Python 3.8 or newer" matches the installed package's
  `Requires-Python: >=3.8` and PyPI's 7.4.2 metadata; "version 3.1 added support for automating
  tasks" matches the RF 3.1 release (published 2018-12-06, "a new major release with Robotic Process
  Automation (RPA) support"). Apache 2.0 and the Foundation sponsorship are correct.
- `docs/100-about/_category_.json` now carries **no** `position`, matching the rule `docs/100-about/20-contribute.md:151-152`
  states — the **§4/#2 sidebar defect is fixed** in the working tree.
- No deprecated RF syntax anywhere in scope: no `Force Tags`, no `Default Tags`, no
  `Run Keyword If`, no `Set * Variable` outside the intentional `Set Variable` in the what-is example.

## Could not verify

- **Screenshot and GIF contents.** IDE-1 #2 claims `pycharm_conf_*.png` / `pycharm_run_*.gif` still
  show the old Language Server plugin. The files exist and are referenced correctly, but I cannot
  read GIF frames, and the PNGs would need a human eye on the plugin chrome. Same for
  `docs/010-start-here/20-install.mdx`'s four Windows GIFs — whether they show a current Python installer UI is unchecked.
  Given SH-5 (the installer itself is deprecated) they are likely stale, but that is inference.
- **IDE-1 #3** — whether RobotCode's native gutter run/debug actions make the
  "Add a Debug Configuration" steps (`docs/010-start-here/40-editors/20-pycharm.mdx:53-56`) unnecessary. Needs a real PyCharm
  installation; not available here.
- **YouTube playlist contents.** youtube.com returned a **0-byte** body to `curl` for the playlist
  page, so I could not count videos or read upload dates. Consequently: whether
  `docs/010-start-here/70-learning-resources.mdx:16-17`'s claims hold — that the official playlist is presented by
  **Pekka Klärck** and that "new videos will be added in the future" — is unverified. What I can
  say is that oEmbed reports the playlist's real title as **"RF beginners tutorial"** on channel
  `@RobotFrameworkChannel`, not "Official Robot Framework Tutorial" as the link text says.
- **SH-4 on a real Linux box.** The PEP 668 refusal and the missing `python3-venv` were reasoned
  from pip's source and Debian packaging policy, not executed — this machine is macOS, and pip
  intentionally exempts virtual environments from the `EXTERNALLY-MANAGED` check, so the marker
  could not be provoked locally.
- **The Slack invite at `slack.robotframework.org`.** 403 from a bot client, as expected for Slack
  shared invites. Not evidence of death; whether the invite token itself is still valid needs a
  browser.

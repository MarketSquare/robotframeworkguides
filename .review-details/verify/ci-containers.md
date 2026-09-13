# Audit: ci-and-containers/

**Scope:** `website/docs/060-ci-and-containers/` — 940 lines total
- `docs/060-ci-and-containers/10-docker.md` (212), `docs/060-ci-and-containers/20-playground.md` (125)
- `docs/060-ci-and-containers/30-ci/index.mdx` (49), `docs/060-ci-and-containers/30-ci/20-github-actions.md` (140), `docs/060-ci-and-containers/30-ci/30-gitlab.md` (154), `docs/060-ci-and-containers/30-ci/40-jenkins.md` (167), `docs/060-ci-and-containers/30-ci/10-azure-devops.md` (76), `docs/060-ci-and-containers/30-ci/50-teamcity.md` (17), `docs/060-ci-and-containers/30-ci/_category_.json`

**Date:** 2026-09-13
**Method:** GitHub API (tags/releases/`action.yml`), Docker Hub v2 API, MCR registry v2 API + config-blob `created` timestamps, PyPI JSON API, `actions/python-versions` manifest, `actions/runner-images` README, vendor docs. `docker` is **not installed** on this machine (`command not found`) — all container claims below come from registry APIs and upstream repos, none from a local pull.

---

## Summary

This section is less catastrophically rotten than feared: nothing on these pages is killed by the `actions/upload-artifact@v3` retirement (the page already uses v4), the referenced Docker images all still exist and two of the three are actively maintained, and every external link resolves. The real damage is in three places. First, three concrete things **would fail or silently misbehave if a reader copied them today**: the `docker run` example in `docs/060-ci-and-containers/10-docker.md` writes results to a path that is not the mounted volume (so the reader's `results/` folder stays empty), the second Jenkinsfile is **not valid Declarative Pipeline** and will not even parse, and the Azure example combines `UsePythonVersion@0` with a self-hosted agent pool, which Microsoft documents as a task failure. Second, the GitHub Actions page is on the wrong side of a deadline that is **ten days away**: `actions/checkout@v3` and `actions/setup-python@v4` both declare `using: node16`, a runtime that no longer exists on runners, and Node 20 is removed from runners on 2026-09-23. Third, the pinned dependency set on that same page (`robotframework==4.1.3`) is three major versions behind RF 7.4.2 and predates `WHILE`, `TRY/EXCEPT` and `VAR`. Existing findings CI-3, CI-5/CI-7 and CI-6 are **confirmed**; CI-4 is **partly refuted** — `PublishBuildArtifacts@1` is not deprecated and does not error, Microsoft merely recommends the pipeline-artifact tasks for performance.

---

## Version currency table

| Page:line | Pinned as | Current today (2026-09-13) | Still works? | Severity |
|---|---|---|---|---|
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:54` | `actions/checkout@v3` | `v7.0.1` (2026-07-20) | Declares `using: node16`; Node 16 removed from runners, force-migrated to Node 24 since 2026-06-16, emits deprecation warnings | 🟠 |
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:57` | `actions/setup-python@v4` | `v7.0.0` (2026-07-20) | Same: `using: 'node16'` | 🟠 |
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:59` | `python-version: '3.10'` | 3.13/3.14 | Yes — `actions/python-versions` manifest has darwin-arm64 builds for 3.10, so it installs on `macos-latest` (arm64). Python 3.10 reaches EOL next month (2026-10) | 🟠 |
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:50` | `runs-on: macos-latest` | label = macOS 26 arm64 | Yes. Chrome 152 / Firefox 155 / Edge 152 / Safari + drivers are preinstalled | 🟡 (cost) |
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:90` | `actions/upload-artifact@v4` | `v7.0.1` (2026-04-10) | Yes — **not** affected by the v3 retirement. Declares `using: 'node20'`, removed from runners 2026-09-23. v7 inputs (`name`/`path`/`retention-days`) are identical → drop-in | 🟠 |
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:110` | `robotframework==4.1.3` | `7.4.2` | Installs, but RF 4.1.3 predates `WHILE`, `TRY/EXCEPT`, `VAR`, and will not run on Python ≥3.12 | 🟠 |
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:109` | `requests==2.32.3` | `2.34.2` | Yes | 🟡 |
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:111` | `robotframework-appiumlibrary==2.1.0` | `3.2.1` | Yes (requires `selenium<=4.16,>=4.0` — consistent with the pinned selenium) | 🟡 |
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:112` | `robotframework-jsonlibrary==0.5` | `0.5` | Yes — already latest | ✅ |
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:113` | `robotframework-pythonlibcore==4.4.1` | `4.6.0` | Yes | 🟡 |
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:114` | `robotframework-seleniumlibrary==6.3.0` | `6.9.0` | Yes | 🟠 |
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:115` | `robotframework-tidy==4.0` | `4.18.0` | Yes | 🟡 |
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:116` | `selenium==4.12` | `4.49.0` | Resolves (PEP 440 zero-pads `4.12` → `4.12.0`); driving preinstalled Chrome 152 with a 2023 Selenium Manager is untested here | 🟠 |
| `docs/060-ci-and-containers/30-ci/30-gitlab.md:34, 86` | `image: marketsquare/robotframework-browser` (implicit `:latest`) | `:latest` = `20.4.0`, pushed 2026-08-19 | Yes, but unpinned → silently jumps majors (19 → 20 happened 2026-06-07) | 🟠 (CI-7) |
| `docs/060-ci-and-containers/10-docker.md:71, 110, 129` | `FROM python:3` | `python:3` == `3.14.7` (2026-09-10) | Yes — RF 7.4.2 declares 3.8–3.14 support. Unpinned major.minor | 🟡 |
| `docs/060-ci-and-containers/10-docker.md:140` | `FROM mcr.microsoft.com/playwright:focal` | Tag exists, manifest 200, but **built 2024-08-16** (config blob `created`). Last focal-flavoured release: `v1.48.2-focal`. Current flavours: `jammy`, `noble`, `resolute` at `v1.63.0` | Builds, but Ubuntu 20.04 → Python 3.8 → `pip install robotframework-browser` is capped at **18.8.1** (20.4.0 requires `>=3.10`, 19.x requires `>=3.9`) | 🟠 |
| `docs/060-ci-and-containers/10-docker.md:160, 207` | `marketsquare/robotframework-browser`, `ppodgorsek/robot-framework:<version>` | see Docker images table | Exist | 🟠 (CI-5) |
| `docs/060-ci-and-containers/30-ci/10-azure-devops.md:42` | `UsePythonVersion@0` | v0 is still current (no v1) | Task version fine; **fails** on the self-hosted pool the example declares — see CC-3 | 🔴 |
| `docs/060-ci-and-containers/30-ci/10-azure-devops.md:44` | `versionSpec: '3.10'` | 3.13/3.14 | See CC-3 | 🟠 |
| `docs/060-ci-and-containers/30-ci/10-azure-devops.md:58` | `PublishBuildArtifacts@1` | @1 is still the current version of this task | Yes, fully supported. MS *recommends* `PublishPipelineArtifact@1` for performance | 🟠 |
| `docs/060-ci-and-containers/30-ci/40-jenkins.md:56, 122-131` | `robot` step params | robot-plugin `6.2.2` (2026-09-07), requires Jenkins 2.479.1 | All used params (`outputPath`, `outputFileName`, `reportFileName`, `logFileName`, `disableArchiveOutput`, `passThreshold`, `unstableThreshold`, `otherFiles`) still exist in master `RobotPublisher.java` | ✅ |
| `docs/060-ci-and-containers/20-playground.md:98` | `ppodgorsek/robot-framework` (implicit `:latest`) | `:latest` 2025-11-12 | Yes (page is already flagged deprecated) | 🟡 |
| `docs/060-ci-and-containers/20-playground.md:40` | `docker/getting-started:pwd` | tag `pwd` last pushed **2020-03-19**; repo last touched 2022-12-22 | Pullable but abandoned (page is deprecated) | 🟡 |

---

## 🔴 High — would fail if run today

| ID | File:line | Finding | Evidence | Suggested fix |
|---|---|---|---|---|
| **CC-1** | `docs/060-ci-and-containers/10-docker.md:101` | The run command writes results to a directory that is **not** the mounted volume, so the reader's `my-project/results/` stays empty — directly contradicting the prose on lines 96–98 ("the results will be written into the folder `my-project/results`"). | Command: `-v /home/user/my-project:/my-project ... "robot --outputdir /project/results  /my-project/tests"`. The mount point is `/my-project`; `/project/results` is an unmounted container path. Robot creates it happily and exits 0, so the failure is silent. (Also two spaces before the test path.) | `--outputdir /my-project/results` |
| **CC-2** | `docs/060-ci-and-containers/30-ci/40-jenkins.md:65-82` | The second Jenkinsfile is **not valid Declarative Pipeline** and will fail at parse time, before any stage runs. It puts a `properties([parameters([...])])` step call and four bare `def` declarations directly inside the `pipeline { }` block. | jenkins.io Pipeline syntax: "Blocks must only consist of Sections, Directives, Steps, or assignment statements"; build parameters use the `parameters` directive; arbitrary Groovy needs a `script` step. A `properties`/`def` at pipeline top level yields `Unknown section "properties"` / `Expected a step`. | Replace `properties([parameters([...])])` with a top-level `parameters { choice(name: …) string(name: …) }` directive, and move the `def include = …` lines **above** the `pipeline {` block (or into `environment { }` / a `script` step). Note the `choice()`/`string()` argument names also differ between the two forms. |
| **CC-3** | `docs/060-ci-and-containers/30-ci/10-azure-devops.md:34-45` | The example declares a **self-hosted** pool (`pool: name: 'Your Agent Pool'`) and then uses `UsePythonVersion@0` with `versionSpec: '3.10'`. On a self-hosted agent this task cannot download Python and fails unless 3.10 was pre-seeded into the tool cache — which the page never mentions. | MS Learn, *UsePythonVersion@0*, Remarks: "**Downloading python versions is not supported on self-hosted agents.**" and "This task will fail if no Python versions are found in `Agent.ToolsDirectory`." The FAQ then describes the manual `$AGENT_TOOLSDIRECTORY/Python/{version}/{platform}` layout a reader would have to build by hand. | Either switch the example to a Microsoft-hosted pool (`pool: vmImage: 'ubuntu-latest'`), or keep the self-hosted pool and add a note that the agent must have the Python version in its tool cache (linking the FAQ), or drop the task and call the agent's own `python -m venv`. Bump `versionSpec` to `'3.12'`/`'3.x'` while there. |

---

## 🟠 Medium — outdated or misleading

| ID | File:line | Finding | Evidence | Suggested fix |
|---|---|---|---|---|
| **CC-4** | `docs/060-ci-and-containers/30-ci/20-github-actions.md:54, 57` | `actions/checkout@v3` and `actions/setup-python@v4` both declare the **Node 16** runtime, which no longer exists on GitHub-hosted runners. They currently run only because the runner force-migrates them, and they log deprecation warnings on every run. | `curl raw.githubusercontent.com/actions/checkout/v3/action.yml` → `using: node16`; same for `actions/setup-python/v4` → `using: 'node16'`. Latest: checkout `v7.0.1` (2026-07-20), setup-python `v7.0.0` (2026-07-20), both `using: node24`. GitHub changelog *Deprecation of Node 20 on GitHub Actions runners* (2025-09-19): runners default to Node 24 from **2026-06-16**, Node 20 **removed 2026-09-23**. | `actions/checkout@v5` or `@v7`; `actions/setup-python@v6` or `@v7`. Pin the major only (`@v7`), as the rest of the ecosystem does. |
| **CC-5** | `docs/060-ci-and-containers/30-ci/20-github-actions.md:90` | `actions/upload-artifact@v4` is three majors behind (`v7.0.1`) and declares `using: 'node20'`, the runtime removed on 2026-09-23. | `action.yml` at tag `v4` → `using: 'node20'`; at `v7` → `using: 'node24'`. v7's inputs are a superset of v4's — `name`, `path`, `retention-days` are unchanged, so the bump is a one-line drop-in. | `uses: actions/upload-artifact@v7` |
| **CC-6** | `docs/060-ci-and-containers/30-ci/20-github-actions.md:108-117` | The `requirements.txt` block pins a 2022-era stack as if it were a sensible starting point. `robotframework==4.1.3` is three majors behind 7.4.2 and predates `WHILE`, `TRY/EXCEPT`, `VAR` and the modern `--parse-include`; it also does not run on Python ≥3.12, quietly locking readers to the old `python-version: '3.10'`. | PyPI: robotframework latest `7.4.2` (`requires_python >=3.8`, classifiers 3.8–3.14); 4.1.3 still carries Python 2.7/Jython/IronPython classifiers. SeleniumLibrary `6.3.0` → `6.9.0`; robotidy `4.0` → `4.18.0`; selenium `4.12.0` → `4.49.0`; pythonlibcore `4.4.1` → `4.6.0`; requests `2.32.3` → `2.34.2`. | Refresh the whole block (or present it as `robotframework`, `robotframework-seleniumlibrary`, … unpinned with a note that real projects pin) and raise `python-version` to `'3.12'`/`'3.13'`. |
| **CC-7** | `docs/060-ci-and-containers/30-ci/20-github-actions.md:72-87` | The job can **never** report failure: the `run` block wraps `robot` in `if ! robot …; then … fi` (which returns 0 either way) and then also sets `continue-on-error: true`. A suite that is entirely red produces a green check. The "Explanation of Workflow Steps" (line 119) does not warn about this. | `if ! robot …; then … fi` exits 0 on both branches; `rebot --merge` exit status is likewise swallowed; `continue-on-error: true` on top of that suppresses even a non-zero step. | Either add an explicit final gate (`rebot --nostatusrc`/check the merged `output.xml`, or drop `continue-on-error` and let the last `rebot` set the status), or state plainly in the prose that this workflow is "always green by design, results live in the artifact". |
| **CC-8** | `docs/060-ci-and-containers/30-ci/30-gitlab.md:40-42, 48-50, 139-141` | Every `artifacts:` block in the page omits `when: always`. GitLab's default is `when: on_success`, so the `reports/` folder — `log.html`, `report.html`, screenshots — is **not** uploaded precisely when the test job fails, i.e. exactly when the reader needs it. The prose on lines 120–123 claims the folder "contains all the test results and screenshots" without that caveat. | GitLab CI/CD YAML reference, `artifacts:when`: default `on_success` — "Upload artifacts only when the job succeeds." | Add `when: always` to each `artifacts:` block, and mention `artifacts:reports:junit` with `robot --xunit xunit.xml` so failures surface in the GitLab MR test widget. |
| **CC-9** | `docs/060-ci-and-containers/10-docker.md:137-149` | The Browser-library Dockerfile is built on a base image Microsoft stopped rebuilding **two years ago**, and the resulting image cannot contain a current Browser library. | MCR registry: `playwright:focal` manifest resolves (HTTP 200), but its config blob `created` = `2024-08-16T20:18:31Z`; the newest focal-flavoured tag is `v1.48.2-focal` (2024-10-25), while current flavours are `v1.63.0-{jammy,noble,resolute}`. `playwright:latest` is also frozen at 2024-08-16. Ubuntu 20.04 ships Python 3.8; PyPI `requires_python` caps `robotframework-browser` at **18.8.1** for 3.8 (19.9.0 for 3.9; 20.4.0 needs `>=3.10`). Ubuntu 20.04 is past end of standard support (archive.ubuntu.com still serves `focal`, so `apt-get update` itself succeeds). | Pin a current flavour, e.g. `FROM mcr.microsoft.com/playwright:v1.63.0-noble`, and note that the version must match what `rfbrowser init` expects — or drop the hand-rolled Dockerfile in favour of the official `marketsquare/robotframework-browser` image already documented below it. |
| **CC-10** | `docs/060-ci-and-containers/10-docker.md:167` | The copy-pasteable run command passes `--security-opt seccomp=seccomp_profile.json`, a file the reader does not have; Docker aborts with `no such file or directory`. Upstream tells you to download it first — the guide drops that step. | Upstream `MarketSquare/robotframework-browser/docker` README: "When testing with chrome we recommend downloading a copy of `seccomp_profile.json`", with a `wget` command. The rest of the sentence (`--ipc=host --user pwuser`, headful support) matches upstream verbatim. | Add the `wget https://raw.githubusercontent.com/MarketSquare/robotframework-browser/main/docker/seccomp_profile.json` line before the run command, or drop the flag from the minimal example. |
| **CC-11** | `docs/060-ci-and-containers/30-ci/30-gitlab.md:34, 86, 90` · `docs/060-ci-and-containers/10-docker.md:160` | Image references carry no tag, i.e. implicit `:latest`. For `marketsquare/robotframework-browser` that is a moving target across **major** versions — `:latest` moved 19.x → 20.x on 2026-06-07 — so a pipeline that passed yesterday can break with no repo change. (Confirms CI-5/CI-7.) | Docker Hub tags API: `latest` = 2026-08-19, alongside `20`, `20.4`, `20.4.0`; `19` line ended 2026-05-14. | Show a pinned tag in the example (`marketsquare/robotframework-browser:20.4.0`) and say in one sentence why. |
| **CC-12** | `docs/060-ci-and-containers/30-ci/10-azure-devops.md:58-64` | `PublishBuildArtifacts@1` publishes reports as a downloadable zip, but the page never publishes **test results**, so the Azure DevOps Tests tab stays empty — the single most useful Azure feature for a test pipeline is missing from a page about running tests. | Robot supports `--xunit`; `PublishTestResults@2` with `testResultsFormat: 'JUnit'` is the standard pairing (it is exactly what the ppodgorsek upstream README shows for Azure). | Add `robot --xunit outputxunit.xml -d Results …` plus a `PublishTestResults@2` step, and switch the artifact task to `PublishPipelineArtifact@1` (see CI-4 discussion below). |

---

## 🟡 Low — cosmetic / consistency

| ID | File:line | Finding | Evidence | Suggested fix |
|---|---|---|---|---|
| **CC-13** | `docs/060-ci-and-containers/10-docker.md:19` | `https://docs.docker.com/get-started/overview/` 301s. | Final URL `https://docs.docker.com/get-started/docker-overview/`. | Update the href. |
| **CC-14** | `docs/060-ci-and-containers/10-docker.md:23` | `https://docs.docker.com/install/` 301s to a different page name. | Final URL `https://docs.docker.com/get-started/get-docker/`. | Update the href. |
| **CC-15** | `docs/060-ci-and-containers/30-ci/30-gitlab.md:145, 148, 152` | All three `docs.gitlab.com/ee/ci/...` links redirect — GitLab dropped the `/ee/` prefix and the `.html` suffix. | `/ee/ci/variables/predefined_variables.html` → `/ci/variables/predefined_variables/`; `/ee/ci/variables/` → `/ci/variables/`; `/ee/ci/` → `/ci/`. | Point straight at the final URLs. |
| **CC-16** | `docs/060-ci-and-containers/10-docker.md:183, 186, 190, 193` | Four entries in the package list point at repos that have since moved owner (GitHub still redirects, so nothing is broken). | `franz-see/Robotframework-Database-Library` → `MarketSquare/…`; `guykisel/robotframework-faker` → `MarketSquare/…`; `bulkan/robotframework-requests` → `MarketSquare/…`; `robotframework/SSHLibrary` → `MarketSquare/SSHLibrary`; `mozilla-services/axe-selenium-python` → `django-commons/…`. | Use the current canonical URLs. |
| **CC-17** | `docs/060-ci-and-containers/30-ci/30-gitlab.md:68-74` | This snippet is the only YAML block in the section that does not parse — it uses bare `...` as an elision marker inside a mapping. Purely illustrative, no reader harm. | `yaml.safe_load` → `while scanning a simple key … could not find expected ':'`. | Optional: `# ...` instead of `...`. |
| **CC-18** | `docs/060-ci-and-containers/20-playground.md:13, 18` | The warning says Play with Docker was discontinued "on 1 March 2026" — Docker's announced date is right, but as of today `labs.play-with-docker.com` still returns 200 and its own banner reads, still in future tense, "Play with Docker will be unavailable starting March 1, 2026." The page also does not mention the replacement Docker points people to. | `curl -sSL labs.play-with-docker.com` → 200 + that banner; Docker Community Forums announcement "Play with Docker is deprecated and will be unavailable starting March 1, 2026. Learn about alternatives"; Docker now points at Docker Docs labs / LabSpaces. | Soften to "Docker deprecated Play with Docker; it has been announced unavailable since 1 March 2026 and should not be relied on", and link the Docker Docs labs / LabSpaces alternative next to the local-Docker pointer. |
| **CC-19** | `docs/060-ci-and-containers/30-ci/20-github-actions.md:50` | `runs-on: macos-latest` for a Selenium/Appium suite is billed at **10× the minute rate** of `ubuntu-latest`, and `ubuntu-24.04` carries the same Chrome 152 / Firefox 155 / Edge 152 + drivers. Nothing on the page explains why macOS was chosen (presumably the Appium pin). | `actions/runner-images` README: `macos-latest` = macOS 26 arm64; Ubuntu 24.04 readme lists Chrome/ChromeDriver/Edge/Firefox/Selenium server. | One sentence: use `ubuntu-latest` unless you need macOS/iOS, which this example does (AppiumLibrary). |
| **CC-20** | `docs/060-ci-and-containers/10-docker.md:207` | `ppodgorsek/robot-framework:<version>` gives no hint which versions exist, and the tag scheme is unusual (image tag tracks RF major, minor/patch are the project's own). | Docker Hub tags: `latest` (2025-11-12), `7.3.1`, `7.3.0`, `7.2.1`, … ; upstream README: "Major version matches the one of Robot Framework; minor and patch versions are specific to this project." | Name a concrete tag and explain the scheme in half a sentence. |

### Suspected, unverified

- `selenium==4.12.0` (`docs/060-ci-and-containers/30-ci/20-github-actions.md:116`) driving the **Chrome 152** preinstalled on current runners: Selenium Manager in 4.12 predates several Chrome-for-Testing endpoint changes, so driver resolution *may* fail. Not reproduced — it would need an actual workflow run, which is out of scope for this audit.
- `docs/060-ci-and-containers/10-docker.md:140-148`: whether `pip3 install --user` on the frozen focal base still succeeds end-to-end (pip 20.0.2 metadata handling, `rfbrowser init` under Node 18) was not executed — `docker` is not installed here. The version ceiling in CC-9 is derived from PyPI metadata, which is independent of that.
- `docs/060-ci-and-containers/30-ci/40-jenkins.md:30-33`: the CSP advice is still what the plugin documents today, but Jenkins' own "Resource Root URL" is the safer modern alternative and the plugin page does not mention it. Flagged as an improvement idea, not an error.

---

## YAML parse results

Every fenced `yaml` block in the section, parsed with `yaml.safe_load_all`:

| File:line | Parses? | Error |
|---|---|---|
| `docs/060-ci-and-containers/30-ci/20-github-actions.md:41-94` | ✅ | — |
| `docs/060-ci-and-containers/30-ci/30-gitlab.md:30-50` | ✅ | — |
| `docs/060-ci-and-containers/30-ci/30-gitlab.md:56-58` | ✅ | — |
| `docs/060-ci-and-containers/30-ci/30-gitlab.md:68-74` | ❌ | `while scanning a simple key … could not find expected ':'` — caused by the intentional `...` elision markers (CC-17), not a real defect |
| `docs/060-ci-and-containers/30-ci/30-gitlab.md:86` | ✅ | — |
| `docs/060-ci-and-containers/30-ci/30-gitlab.md:95-96` | ✅ | — |
| `docs/060-ci-and-containers/30-ci/30-gitlab.md:106-109` | ✅ | — |
| `docs/060-ci-and-containers/30-ci/30-gitlab.md:115-117` | ✅ | — |
| `docs/060-ci-and-containers/30-ci/30-gitlab.md:132-141` | ✅ | — |
| `docs/060-ci-and-containers/30-ci/10-azure-devops.md:29-64` | ✅ | — |

Groovy blocks (`docs/060-ci-and-containers/30-ci/40-jenkins.md`) are not YAML and were reviewed by hand — see CC-2.

**Positive check:** the `showLineNumbers` annotations under the Azure snippet (`docs/060-ci-and-containers/30-ci/10-azure-devops.md:66-71`) were verified line by line against the rendered block and are all **correct** (6–7 `pool`, 10 `job`, 14–17 `UsePythonVersion@0`, 19–22 install, 24–28 run, 30–36 publish).

---

## Docker images

| Image | Referenced in | Exists? | Last updated | Current tags |
|---|---|---|---|---|
| `ppodgorsek/robot-framework` | `docs/060-ci-and-containers/10-docker.md:172-208`, `docs/060-ci-and-containers/20-playground.md:98` | ✅ active, 3.26M pulls | **2025-11-12** | `latest`, `7.3.1`, `7.3.0`, `7.2.1`, `7.2.0`, `7.1.0`, `7.0.0`, `6.1.0`, `5.0.0`, … (19 tags). Base = `FROM fedora:42`. Contents: RF 7.3.2, Browser 19.7.0, SeleniumLibrary 6.7.1, Pabot 5.0.0, **Firefox 144 / Chrome for Testing 139 / Microsoft Edge 142**, AWS CLI 1.42.11 |
| `marketsquare/robotframework-browser` | `docs/060-ci-and-containers/10-docker.md:155-170`, `docs/060-ci-and-containers/30-ci/30-gitlab.md:34, 86` | ✅ active, 561k pulls | **2026-08-19** | `latest` = `20.4.0`; also `20`, `20.4`, `20.3`, `20.2`, `20.1`, `20.0`, `19`, `19.15.x`, … (204 tags) |
| `mcr.microsoft.com/playwright:focal` | `docs/060-ci-and-containers/10-docker.md:140` | ✅ tag resolves (HTTP 200, multi-arch amd64+arm64) | **2024-08-16** (config blob `created`) — frozen | Focal line ends at `v1.48.2-focal`. Live flavours today: `v1.63.0-jammy`, `-noble`, `-resolute`. `playwright:latest` is also frozen at 2024-08-16 |
| `python:3` (Docker Official) | `docs/060-ci-and-containers/10-docker.md:71, 110, 129` | ✅ | 2026-09-10 | `3` shares a digest with `latest`, `3.14`, `3.14.7` |
| `docker/getting-started:pwd` | `docs/060-ci-and-containers/20-playground.md:40` | ✅ tag exists | tag `pwd` pushed **2020-03-19**; repo 2022-12-22 | `latest`, `vscode`, `pwd` — effectively abandoned (page already deprecated) |
| `nginx` | `docs/060-ci-and-containers/20-playground.md:109` | ✅ | 2026-09-04 | actively maintained |

Note on the frontmatter of `docs/060-ci-and-containers/10-docker.md:8` — "Microsoft no longer publishes unversioned playwright tags, so this image reference is stale". The **conclusion** is right but the **reason** is not: `:focal` and `:latest` both still resolve at MCR; they are simply not rebuilt any more (both dated 2024-08-16). Worth rewording so nobody "verifies" it by curling the tag and concludes the note is wrong.

---

## External links checked

All 33 external URLs in the section were fetched with redirects followed (browser UA). **Zero dead links.** No `robotframework.org` SPA links appear anywhere in this section, so the GitHub-Pages 404 caveat did not come into play.

| URL | Status (final URL after redirects) | Verdict |
|---|---|---|
| `docs.docker.com/get-started/overview/` | 200 → `docs.docker.com/get-started/docker-overview/` | 🟡 moved (CC-13) |
| `docs.docker.com/install/` | 200 → `docs.docker.com/get-started/get-docker/` | 🟡 moved (CC-14) |
| `docs.docker.com/engine/install/` | 200 (no redirect) | ✅ |
| `docs.docker.com/engine/install/ubuntu/` | 200 (no redirect) | ✅ |
| `docs.docker.com/reference/` | 200 | ✅ |
| `www.paulsblog.dev/how-to-install-docker-without-docker-desktop-on-windows/` | 200 | ✅ third-party blog, still live |
| `hub.docker.com/_/python` | 200 | ✅ |
| `hub.docker.com/` | 200 | ✅ |
| `hub.docker.com/signup` | 200 → `app.docker.com/signup` | ✅ (redirect is Docker's own) |
| `labs.play-with-docker.com/` | 200, shows deprecation banner | 🟡 see CC-18 |
| `github.com/MarketSquare/robotframework-browser/tree/main/docker` | 200 | ✅ |
| `github.com/ppodgorsek/docker-robot-framework` | 200 | ✅ |
| `docs.github.com/en/actions` | 200 | ✅ |
| `docs.gitlab.com/ee/ci/` | 200 → `docs.gitlab.com/ci/` | 🟡 (CC-15) |
| `docs.gitlab.com/ee/ci/variables/` | 200 → `docs.gitlab.com/ci/variables/` | 🟡 (CC-15) |
| `docs.gitlab.com/ee/ci/variables/predefined_variables.html` | 200 → `docs.gitlab.com/ci/variables/predefined_variables/` | 🟡 (CC-15) |
| `plugins.jenkins.io/robot/` | 200 | ✅ plugin 6.2.2, released 2026-09-07 |
| `plugins.jenkins.io/robot/#plugin-content-log-file-not-showing-properly` | 200, anchor section still present | ✅ |
| `learn.microsoft.com/en-us/azure/devops/pipelines/` | 200 → `…/pipelines/?view=azure-devops` | ✅ |
| `github.com/robotframework/robotframework` | 200 | ✅ |
| `github.com/MarketSquare/robotframework-browser` | 200 | ✅ |
| `github.com/franz-see/Robotframework-Database-Library` | 200 → `github.com/MarketSquare/Robotframework-Database-Library` | 🟡 owner moved (CC-16) |
| `github.com/Snooz82/robotframework-datadriver` | 200 | ✅ |
| `github.com/testautomation/DateTimeTZ` | 200 | ✅ |
| `github.com/guykisel/robotframework-faker` | 200 → `github.com/MarketSquare/robotframework-faker` | 🟡 owner moved (CC-16) |
| `github.com/kowalpy/Robot-Framework-FTP-Library` | 200 | ✅ |
| `pypi.org/project/robotframework-imaplibrary2/` | 200 | ✅ |
| `github.com/mkorpela/pabot` | 200 | ✅ |
| `github.com/bulkan/robotframework-requests` | 200 → `github.com/MarketSquare/robotframework-requests` | 🟡 owner moved (CC-16) |
| `github.com/robotframework/SeleniumLibrary` | 200 | ✅ |
| `github.com/robotframework/SSHLibrary` | 200 → `github.com/MarketSquare/SSHLibrary` | 🟡 owner moved (CC-16) |
| `github.com/mozilla-services/axe-selenium-python` | 200 → `github.com/django-commons/axe-selenium-python` | 🟡 owner moved (CC-16) |
| `pypi.org/project/awscli/` | 200 | ✅ |
| `github.com/MarketSquare/robotframeworkguides/issues/new` | 200 → GitHub login (expected for an unauthenticated issue form) | ✅ |

---

## Confirmed / refuted existing findings

**CI-3 — `docs/060-ci-and-containers/10-docker.md:166-187`, ppodgorsek package list: ✅ CONFIRMED, in full.**
Upstream Docker Hub description (fetched 2026-09-13) lists **Firefox 144, Chrome for Testing 139, Microsoft Edge 142** — the guide names only "Firefox" and "Chromium". The base is `FROM fedora:42` (upstream `Dockerfile`, master). The image ships **Robot Framework 7.3.2** and, notably, the **Browser (Playwright) library 19.7.0**, which the guide's list also omits even though it lists Browser library as a link. Library versions in the image today: DatabaseLibrary 2.1.4, Datadriver 1.11.2, DateTimeTZ 1.0.6, Faker 6.0.0, FTPLibrary 1.9, IMAPLibrary2 0.4.11, Pabot 5.0.0, Requests 0.9.7, SeleniumLibrary 6.7.1, SSHLibrary 3.8.0, Axe 2.1.6, AWS CLI 1.42.11. Upstream also documents `--shm-size=1g`, `ROBOT_THREADS`, `ROBOT_RERUN_MAX_ROUNDS`, `ROBOT_TEST_RUN_ID` and the implicit `--user=1000:1000` — none mentioned in the guide. The guide's `docker run` skeleton itself still matches upstream exactly.

**CI-4 — `docs/060-ci-and-containers/30-ci/10-azure-devops.md:43-49`, `PublishBuildArtifacts@1`: ⚠️ PARTLY REFUTED.**
The task is **not** deprecated, not legacy-by-any-Microsoft-label, and does not error. MS Learn *PublishBuildArtifacts@1* (doc updated 2026-09-01) still documents `@1` as the current version of the task, and its only relevant sentence is a soft recommendation: *"If you're using Azure DevOps Services, we recommend using Download Pipeline Artifacts and Publish Pipeline Artifacts for faster performance."* So the correct framing for the fix is "switch to `PublishPipelineArtifact@1` because it is faster", not "the task you used is deprecated". Recommended replacement name confirmed: `PublishPipelineArtifact@1` (and `DownloadPipelineArtifact@2` on the consuming side). The *more* serious problem on this page is CC-3 above, which the original finding did not catch.

**CI-5 / CI-7 — unpinned / outdated versions: ✅ CONFIRMED, with data.**
`image: marketsquare/robotframework-browser` (docs/060-ci-and-containers/30-ci/30-gitlab.md:34, 86) is indeed implicit `:latest`, and `:latest` is a genuinely moving target: it crossed a **major** boundary (19 → 20) on 2026-06-07 and now points at 20.4.0 (2026-08-19). `versionSpec: '3.10'` (docs/060-ci-and-containers/30-ci/10-azure-devops.md:44) is two minors behind and one month from EOL. Adjacent unpinned references found by this audit and worth folding into the same fix: `FROM python:3` (three occurrences in `docs/060-ci-and-containers/10-docker.md`, currently 3.14.7), and `ppodgorsek/robot-framework` untagged in `docs/060-ci-and-containers/20-playground.md:98`.

**CI-6 — `docs/060-ci-and-containers/30-ci/50-teamcity.md` empty stub: ✅ CONFIRMED.**
17 lines, `status: draft`, "No content yet 😿". It is nonetheless advertised as a full peer of the other four CI systems in the `docs/060-ci-and-containers/30-ci/index.mdx` card grid (line 45-49) with a marketing blurb, so a reader who picks that card gets nothing. Either mark the card as a stub in the grid or drop it until content exists. (Judgement call for the maintainer — flagging, not proposing removal.)

**RoboCorp leftovers: ✅ NONE.**
`grep -rniE "robocorp|rcc|rpaframework|rpa\.|robot cloud|control room"` across all eight pages returns zero matches. This section is clean.

---

## Could not verify

- **Whether `actions/checkout@v3` / `actions/setup-python@v4` actually still execute successfully today under the forced Node 24 migration.** GitHub's changelog documents the force-migration and the 2026-09-23 Node 20 removal, and the actions' `action.yml` files prove they declare `node16`. Whether their bundled JS survives Node 24 could only be settled by triggering a real workflow run, which the audit brief forbids. The finding is therefore filed as 🟠 with an explicit "and this is 10 days from a hard deadline" note rather than as 🔴.
- **Anything requiring a local container build or run.** `docker` is not installed on this machine (`which docker` → not found), so `docker manifest inspect`, `docker build` of the two Dockerfiles, and the `ppodgorsek` / `marketsquare` run commands were not executed. All image claims above come from the Docker Hub v2 API and the MCR registry v2 API (manifests plus config-blob `created` timestamps), which is sufficient for existence, freshness and tag questions but not for "does this Dockerfile still build".
- **Play with Docker's actual functional state.** The landing page responds and still shows a future-tense banner, but creating an instance requires a Docker Hub login, which was not attempted. The page's deprecation warning is directionally correct either way.
- **TeamCity currency.** Nothing to audit — the page has no technical content.

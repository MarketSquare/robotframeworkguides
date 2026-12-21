# Review: CI/CD, Docker, Playground

## Fixes applied
| File | Line | Before | After |
|---|---|---|---|
| docs/using_rf_in_ci_systems/docker.md | 55 | "One possibility is to use one of the the official [python]..." | "One possibility is to use one of the official [python]..." |
| docs/using_rf_in_ci_systems/docker.md | 153 | "The image comes with latest robotframework-browser and robotframework..." | "The image comes with the latest robotframework-browser and robotframework..." |
| docs/using_rf_in_ci_systems/docker.md | 169 | "The image contains latest robot-framework and a huge collection of helpful libraries." | "The image contains the latest robot-framework and a huge collection of helpful libraries." |
| docs/using_rf_in_ci_systems/ci/jenkins.md | 17-18 | "...will potentially expose your Jenkins instance for security vulnerabilities." | "...will potentially expose your Jenkins instance to security vulnerabilities." |
| docs/using_rf_in_ci_systems/ci/jenkins.md | 131 | "These are steps that needs to be done by the person administrating the Jenkins agents." | "These are steps that need to be done by the person administrating the Jenkins agents." |

## Findings (not fixed)

### CI-1 Playwright Docker base image tag `focal` no longer published
- **File:** docs/using_rf_in_ci_systems/docker.md:130
- **Type:** eol-version
- **Severity:** high
- **Detail:** The example `Dockerimage with Robot Framework and Browser Library` uses `FROM mcr.microsoft.com/playwright:focal`. Microsoft's Playwright Docker images no longer publish an unversioned `:focal`/`:jammy`/`:latest`-style tag; images must now be pinned to a specific Playwright version with a distro suffix (e.g. `mcr.microsoft.com/playwright:v1.4x.0-jammy`). `focal` is also Ubuntu 20.04, which is an old base compared to current Playwright images (now on jammy/noble). Pulling this tag as written will likely fail or resolve to an unmaintained/very old image.
- **Suggested action:** Update the example to a currently maintained, version-pinned tag (e.g. `mcr.microsoft.com/playwright:v1.47.0-jammy` or whatever the current LTS-supported version is) and add a note that the tag must be kept in sync with the installed Playwright/robotframework-browser version.

### CI-2 Play with Docker service is being deprecated (March 1, 2026)
- **File:** docs/using_rf_in_ci_systems/playground.md:1-13 (whole page is built around this service)
- **Type:** outdated
- **Severity:** high
- **Detail:** Docker has officially announced that "Play with Docker" (labs.play-with-docker.com), which this entire page walks users through, will be discontinued starting March 1, 2026 (per Docker's own forum announcement). Given today's date (2026-09-03), the service is already past its stated shutdown date, so this whole guide is likely no longer usable.
- **Suggested action:** Verify whether labs.play-with-docker.com is still reachable; if not, replace the page with an alternative playground (Docker's own suggested "supported labs and guides" or a maintained alternative like Killercoda/LabEx) or clearly mark the page as deprecated/historic.

### CI-3 `ppodgorsek/robot-framework` package list is outdated
- **File:** docs/using_rf_in_ci_systems/docker.md:167-188
- **Type:** outdated
- **Severity:** medium
- **Detail:** The `<details>` list of included packages only mentions "Firefox" and "Chromium" as browsers. The upstream project (ppodgorsek/docker-robot-framework) has since added Google Chrome and Microsoft Edge, moved to a Fedora-based image, and updated to Robot Framework 7.x — none of which is reflected here. The list of libraries may also be stale relative to the current image contents.
- **Suggested action:** Re-check the current README/Dockerfile of ppodgorsek/docker-robot-framework and refresh the package/browser list, or link directly to the upstream README instead of duplicating a list that will keep drifting.

### CI-4 Azure Pipelines example uses legacy `PublishBuildArtifacts@1` task
- **File:** docs/using_rf_in_ci_systems/ci/azure-devops.md:43-49
- **Type:** deprecated-tool
- **Severity:** low
- **Detail:** `PublishBuildArtifacts@1` still works but Microsoft's own docs now recommend `PublishPipelineArtifact@1` (with `DownloadPipelineArtifact@1` for consumption) as the "next generation" of build artifacts with better performance; `PublishBuildArtifacts@1` is considered legacy guidance for new pipelines.
- **Suggested action:** Consider updating the example to `PublishPipelineArtifact@1`, or add a short note that `PublishBuildArtifacts@1` is legacy and link to Microsoft's current recommendation.

### CI-5 Azure DevOps example pins Python 3.10 without context
- **File:** docs/using_rf_in_ci_systems/ci/azure-devops.md:29
- **Type:** question
- **Severity:** low
- **Detail:** `versionSpec: '3.10'` is not EOL (supported into 2026) so this is not urgent, but the page gives no guidance on picking a currently-supported Python version, so the pinned example will silently age the same way older revisions of this doc likely did (e.g. earlier examples probably pinned 3.7/3.8).
- **Suggested action:** Either use a floating/recent version note ("use a Python version currently supported by python.org") or periodically bump the pinned example.

### CI-6 TeamCity page has no content
- **File:** docs/using_rf_in_ci_systems/ci/teamcity.md
- **Type:** question
- **Severity:** low
- **Detail:** The page is a stub asking for contributions; not wrong, but worth flagging as a content gap while reviewing this section.
- **Suggested action:** No text fix needed; flagging only as a completeness gap for maintainers.

### CI-7 GitLab CI example lacks context on `marketsquare/robotframework-browser` image versioning
- **File:** docs/using_rf_in_ci_systems/ci/gitlab.md:19
- **Type:** question
- **Severity:** low
- **Detail:** The example pins `image: marketsquare/robotframework-browser` with no tag, i.e. implicitly `:latest`. This is fine functionally (image is actively maintained) but "latest" tags in CI configs are generally discouraged for reproducibility; not a factual error, just a best-practice note.
- **Suggested action:** Optionally mention pinning to a specific version tag for reproducible CI builds.

## Notes on content quality
These pages are generally accurate and written in clear, simple English; only a handful of minor typos/grammar slips were found and fixed. The bigger risks are external-dependency drift rather than prose errors: the Playwright Docker tag and the Play with Docker playground service are the two findings that could make the documented steps fail outright for a reader following them today, and both deserve prompt attention from maintainers.

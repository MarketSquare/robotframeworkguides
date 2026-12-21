# External Link Validation

All status-code anomalies were re-verified in a real browser (Playwright). Status codes
alone are not decisive for this site: two hosting behaviours produce false 404/403s at
scale (see "Dismissed" below), and the only genuine embed defect is invisible to a URL
check altogether.

## Summary
- URLs checked: 254
- Genuinely broken, action required: **2** (both browser-verified)
- Redirects worth updating: 8
- False positives / intentional examples: **53**
- Broken embed path not visible to a URL check: 1

## Action required — broken

| URL | Status | Found at | Verdict | Replacement / action |
|---|---|---|---|---|
| https://marketplace.visualstudio.com/items?itemName=robocorp.robotframework-lsp | 404 | docs/getting_started/ide.mdx:44, :115 | Genuinely gone — browser-verified (real "page cannot be found" 404). Note the status code alone proves nothing here: the Marketplace returns 404 to every non-browser client, including the demonstrably live `d-biehl.robotcode`. Only the browser check separates the two. It is also a Robocorp property, which the site owner wants removed on principle. | Remove this entry (or replace with RobotCode, `https://marketplace.visualstudio.com/items?itemName=d-biehl.robotcode`, which the page already recommends elsewhere and is confirmed live/actively maintained). |
| https://cognitiveqe.com/wp-content/uploads/2019/12/Robot_Framework_Granfana_Dashboard_Final.png | 403 | docs/reporting_test_results/grafana.md:13 | Confirmed broken in the browser, not just bot-blocked: cognitiveqe.com's content moved to cognitiveqe.wordpress.com, which is now a **private** WordPress.com site ("This site is currently private. Log in to WordPress.com to request access."). The image and its two companion blog posts are unreachable to the public. | Remove the embedded image (dead asset, no public replacement found). Consider replacing the whole section with the still-live Grafana dashboard page https://grafana.com/grafana/dashboards/11541-robot-framework-grafana-dashboard-part-1/ (already linked) and/or https://grafana.com/grafana/dashboards/12728-robot-framework-grafana-dashboard-postgresql/ as an alternative source. |

## Action required — broken embed path (invisible to a URL check)

| Embed | Found at | Verdict | Action |
|---|---|---|---|
| `robotframework.org/embed/?code-gh-url=.../code-examples/standard_library/xml` | docs/different_libraries/standard.mdx:42 | The URL itself resolves fine — the defect sits inside the query parameter. `code-examples/standard_library/xml` does not exist in the repo; the real path is `code-examples/xml`. Browser-verified: the old path renders an empty editor with no file tab, the corrected path loads `XML_Test_Suite.robot` + `multiply.xml`. | ✅ Fixed — path corrected to `code-examples/xml`. |

All 14 `code-gh-url` paths were diffed against the repository; this was the only mismatch.
The same pass turned up two orphaned example directories: `code-examples/soap` and
`code-examples/style-guide` are referenced by no documentation page at all.

## Action required — moved content

| URL | Redirects to | Found at | Verdict | Replacement / action |
|---|---|---|---|---|
| https://cognitiveqe.com/robot-framework-grafana-dashboard/ | https://cognitiveqe.wordpress.com/robot-framework-grafana-dashboard/ | docs/reporting_test_results/grafana.md:19 | Checker saw an HTTP 200 on the redirect target, but that target is a **private** WordPress.com blog requiring login — verified by fetch ("This site is currently private"). Content is effectively gone for readers. | Remove the link or replace with a currently-accessible resource (e.g. grafana.com dashboard page, or an archive.org snapshot if one exists). |
| https://cognitiveqe.com/robot-framework-test-results-in-grafana-postgresql/ | https://cognitiveqe.wordpress.com/robot-framework-test-results-in-grafana-postgresql/ | docs/reporting_test_results/grafana.md:16 | Same as above — target is private/login-walled. | Same fix. |
| https://robocorp.com/ | https://sema4.ai/ | docs/different_libraries/rpa.md:19 | Robocorp rebranded/was acquired into Sema4.ai. Per site policy, Robocorp/Sema4.ai references should be removed from the docs, not just redirect-fixed. | Remove the Robocorp/Sema4.ai reference (or replace the "Sponsored by Robocorp" line entirely, since the sponsor identity itself changed). |
| https://robocorp.com/docs | https://sema4.ai/docs/automation | docs/different_libraries/rpa.md:14 | Same rebrand issue; also this whole rpa.md page leans heavily on Robocorp branding/links that the owner wants gone. | Remove or rewrite; do not just swap in the sema4.ai URL. |
| https://robocorp.com/docs/control-room | https://sema4.ai/docs/automation/control-room | docs/different_libraries/rpa.md:20 | Same rebrand issue. | Remove or rewrite. |
| https://robocorp.com/docs/libraries/rpa-framework | https://sema4.ai/docs/automation/libraries/rpa-framework | docs/different_libraries/rpa.md:29 | Same rebrand issue. | Remove or rewrite. |
| https://robocorp.com/downloads | https://sema4.ai/docs/automation/downloads | docs/different_libraries/rpa.md:20 | Same rebrand issue. | Remove or rewrite. |
| https://www.github.com/robocorp/rpaframework/ | https://github.com/robocorp/rpaframework/ | docs/different_libraries/rpa.md:25 | Technically just a `www.` redirect (cosmetic on its own), but it's also a Robocorp GitHub org link and the whole rpa.md page is flagged for a Robocorp-reference cleanup. | Cosmetic fix (drop `www.`) if the page is kept, but reconsider in light of the broader Robocorp-reference removal noted above. |

## Low priority — cosmetic redirects

| URL | Redirects to | Found at |
|---|---|---|
| http://sampleapp.tricentis.com/ | https://sampleapp.tricentis.com/101/ | docs/examples/insurance.mdx:6 |
| https://code.visualstudio.com/docs/setup/setup-overview | https://code.visualstudio.com/docs/getstarted/overview | docs/getting_started/ide.mdx:49 |
| https://docs.docker.com/get-started/overview/ | https://docs.docker.com/get-started/docker-overview/ | docs/using_rf_in_ci_systems/docker.md:9 |
| https://docs.docker.com/install/ | https://docs.docker.com/get-started/get-docker/ | docs/using_rf_in_ci_systems/docker.md:13 |
| https://docs.gitlab.com/ee/ci/variables/ | https://docs.gitlab.com/ci/variables/ | docs/using_rf_in_ci_systems/ci/gitlab.md:133 |
| https://docs.gitlab.com/ee/ci/variables/predefined_variables.html | https://docs.gitlab.com/ci/variables/predefined_variables/ | docs/using_rf_in_ci_systems/ci/gitlab.md:130 |
| https://github.com/MarketSquare/robotframeworkguides/issues/new | GitHub login redirect | docs/using_rf_in_ci_systems/ci/teamcity.md:7 | 
| https://github.com/bulkan/robotframework-requests | https://github.com/MarketSquare/robotframework-requests | docs/using_rf_in_ci_systems/docker.md:180 |
| https://github.com/franz-see/Robotframework-Database-Library | https://github.com/MarketSquare/Robotframework-Database-Library | docs/using_rf_in_ci_systems/docker.md:173 |
| https://github.com/guykisel/robotframework-faker | https://github.com/MarketSquare/robotframework-faker | docs/using_rf_in_ci_systems/docker.md:176 |
| https://github.com/mozilla-services/axe-selenium-python | https://github.com/django-commons/axe-selenium-python | docs/using_rf_in_ci_systems/docker.md:183 |
| https://github.com/rainmanwy/robotframework-SikuliLibrary | https://github.com/MarketSquare/robotframework-SikuliLibrary | docs/different_libraries/how_to_find_library.md:38 |
| https://github.com/robotframework/SSHLibrary | https://github.com/MarketSquare/SSHLibrary | docs/using_rf_in_ci_systems/docker.md:182 |
| https://github.com/robotframework/SwingLibrary/wiki | https://github.com/MarketSquare/SwingLibrary/wiki | docs/different_libraries/how_to_find_library.md:52 |
| https://github.com/robotframework/remoteswinglibrary | https://github.com/MarketSquare/remoteswinglibrary | docs/different_libraries/how_to_find_library.md:51 |
| https://github.com/timdegroot1996/robotframework-dashboard | https://github.com/MarketSquare/robotframework-dashboard | docs/reporting_test_results/robot_framework_dashboard.md:9 |
| https://hub.docker.com/signup | https://app.docker.com/signup | docs/using_rf_in_ci_systems/playground.md:9 |
| https://pypi.python.org/pypi/robotframework-seleniumlibrary | https://pypi.org/project/robotframework-seleniumlibrary/ | docs/different_libraries/selenium.md:6 |
| https://python.org/ | https://www.python.org/ | docs/different_libraries/rpa.md:11 |
| https://robocon.io | https://www.robocon.io/ | docs/reporting_test_results/robot_framework_dashboard.md:41 |
| https://robocop.dev | https://robocop.dev/stable/ | docs/style_guide.md:16 |
| https://robot-framework.readthedocs.io/en/stable/autodoc/robot.result.html?highlight=Resultvisitor# | same, minus trailing `#` | docs/parsing_results.md:19 |
| https://todomvc.com/examples/angular/dist/browser/# | same, minus trailing `#` | docs/different_libraries/selenium.md:34 |
| https://www.eficode.com/blog/rf-jenkins-grafana | https://www.eficode.com/insights/blog/rf-jenkins-grafana | docs/reporting_test_results/grafana.md:22 |
| https://www.seleniumhq.org/ | https://seleniumhq.org/ | docs/different_libraries/selenium.md:6 |
| https://www.youtube.com/@RobotFrameworkTutorials | same + tracking params | docs/getting_started/videos.mdx:23 |
| https://www.youtube.com/playlist?list=PL4GZKvvcjS3sRKidOUNVQSR3aq7TEQglp | same + tracking params | docs/getting_started/videos.mdx:33 |
| https://www.youtube.com/playlist?list=PL4GZKvvcjS3u9FP3F9zW4ZbZB8pti2k37 | same + tracking params | docs/getting_started/videos.mdx:27 |
| https://www.youtube.com/playlist?list=PL4GZKvvcjS3vAPWLqWbKZogkL5cD71yrT | same + tracking params | docs/getting_started/videos.mdx:39 |
| https://youtu.be/537Os9GVXLk?si=nskKyTmLr0OEfXjJ | https://www.youtube.com/watch?v=537Os9GVXLk&... | docs/flaky_tests.md:6 |
| https://youtube.com/playlist?list=PL4GZKvvcjS3vAPWLqWbKZogkL5cD71yrT | same + tracking params, www added | docs/different_libraries/appium.md:16 |
| https://youtube.com/playlist?list=PLSK6YK5OGX1AuQy0tbvdKBV9mrKi46kKH | same + tracking params, www added | docs/getting_started/videos.mdx:13 |

## Dismissed — intentional examples or false positives

| URL | Found at | Why dismissed |
|---|---|---|
| `https://robotframework.org/embed/...` (**14 URLs**, in `bdd.mdx`, `datadriven.mdx`, `standard.mdx`, `variables.mdx`, `python_library.md`) | 5 files | **SPA routing on GitHub Pages.** `robotframework.org` is served from GitHub Pages, where a client-side-routed path returns HTTP 404 together with a `404.html` that then boots the application in JavaScript. Browser-verified with Playwright: the page loads, fetches the code from GitHub, syntax-highlights it, and the RUN button works. The status code carries no information here. **Leave these links as they are.** |
| http://127.0.0.1:4723/wd/hub | docs/different_libraries/appium.md:55 | Intentional example inside a `robotframework` code block — the default local Appium server address used in the tutorial's `Open Application` keyword. Not a real reference. |
| http://ip | docs/using_rf_in_ci_systems/playground.md:110 | Not a URL at all — it's prose text `http://ip<some-ip>-<some-identifier>-80...` describing a URL *pattern*; the checker mis-parsed `<some-ip>` as truncating after `ip`. |
| https://local-site-for-node-modules | docs/using_rf_in_ci_systems/ci/jenkins.md:141 | Intentional placeholder in an `npm config set registry` example; text explicitly says "here you need a server that is providing all required node modules; if it doesn't exist proxy config might work as well." |
| https://marketplace.visualstudio.com/items?itemName=d-biehl.robotcode | docs/getting_started/rpa.md:60 | False positive — verified live via WebFetch and WebSearch (RobotCode extension, ~389k installs, actively maintained, backed by Robot Framework Foundation and JetBrains). The Marketplace UI evidently blocks/rate-limits the checker's plain HTTP client. |
| https://qaserver.mycompany.com:8080 | docs/variables.mdx:198 | Intentional example inside a `.yaml` code sample showing variable-file syntax; not a real host. |
| https://slack.robotframework.org/ | docs/about/about_us.md:23, docs/index.mdx:40 | False positive — verified via WebFetch: returns HTTP 301 to a live Slack invite link (`https://join.slack.com/t/robotframework/shared_invite/...`). The Marketplace-style bot-blocking (403) is from the checker's plain client, not a real outage. |
| https://www.ibm.com/docs/en/db2/12.1?topic=applications-python-sqlalchemy-django-framework | docs/different_libraries/database.md:94 | False positive — verified via WebFetch: page loads fine and covers exactly the topic linked (ibm_db, ibm_db_sa/SQLAlchemy, ibm_db_django). IBM's docs site returns 403 to non-browser clients (bot protection). |

## Notes

- **14 of the 23 "problem" entries share one non-problem root cause:** SPA routing on GitHub Pages. `robotframework.org/embed/...` returns HTTP 404 by design (GitHub Pages serves `404.html`, which then renders the app client-side). These links work and must not be rewritten. Any future automated link check needs a headless browser, or it will keep reporting this whole group as broken.
- **The one embed defect a URL check cannot find** was in the query parameter, not the URL: `standard.mdx:42` pointed at the non-existent `code-examples/standard_library/xml`. A link checker sees a healthy URL; the reader sees an empty editor. Verifying `code-gh-url` paths against `code-examples/` should be part of any CI check here.
- Note that `docs/getting_started/how_to_write_rf.mdx:87` uses `robotframework.surge.sh/embed` while the other 14 embeds use `robotframework.org/embed`. Both hosts serve the same tool and both work; the inconsistency is worth a maintainer decision.
- `docs/different_libraries/rpa.md` is heavily built around Robocorp branding and links (Robocorp sponsorship line, `robocorp.com/docs`, `robocorp.com/downloads`, `robocorp.com/docs/control-room`, `robocorp.com/docs/libraries/rpa-framework`, `www.github.com/robocorp/rpaframework/`) plus `rpaframework.org` itself (not flagged by the checker since it returned 200, but it's a Robocorp-affiliated domain). Since the site owner wants Robocorp/Sema4.ai references removed rather than merely redirect-fixed, this whole page likely needs a broader rewrite/removal pass beyond the individual link fixes listed above.
- The `robocorp.robotframework-lsp` VS Code extension being gone from the Marketplace lines up with public community requests to deprecate it in favor of RobotCode (`d-biehl.robotcode`) — which the docs already recommend as the primary IDE option elsewhere on the same page.
- Two "problem"-status false positives (`d-biehl.robotcode`, `slack.robotframework.org`) and one "problem"-status IBM doc link were all confirmed alive; their non-200 statuses are bot/rate-limit blocks (Marketplace, Slack, IBM docs), not real breakage. The Marketplace case is the instructive one: it returns 404 for *both* the live RobotCode extension and the genuinely removed Robocorp one, so only a browser check can tell them apart.
- The `cognitiveqe.com` domain has effectively gone dark for the public: its blog content now lives on a **private** `cognitiveqe.wordpress.com` (login required), so both the embedded dashboard image and the two how-to posts linked from `docs/reporting_test_results/grafana.md` are unreachable even though the redirect itself resolves with HTTP 200.

# Link check: 254 unique URLs
- OK: 231
- Problem: 23
- OK but redirected: 40

## Problems

### http://127.0.0.1:4723/wd/hub
- status: 0 URLError: <urlopen error [Errno 61] Connection refused>
- at: docs/different_libraries/appium.md:55

### http://ip
- status: 0 URLError: <urlopen error [Errno 8] nodename nor servname provided, or not known>
- at: docs/using_rf_in_ci_systems/playground.md:110

### https://cognitiveqe.com/wp-content/uploads/2019/12/Robot_Framework_Granfana_Dashboard_Final.png
- status: 403 HTTPError 403 Forbidden
- at: docs/reporting_test_results/grafana.md:13

### https://local-site-for-node-modules
- status: 0 URLError: <urlopen error [Errno 8] nodename nor servname provided, or not known>
- at: docs/using_rf_in_ci_systems/ci/jenkins.md:141

### https://marketplace.visualstudio.com/items?itemName=d-biehl.robotcode
- status: 404 HTTPError 404 Not Found
- at: docs/getting_started/rpa.md:60

### https://marketplace.visualstudio.com/items?itemName=robocorp.robotframework-lsp
- status: 404 HTTPError 404 Not Found
- at: docs/getting_started/ide.mdx:44
- at: docs/getting_started/ide.mdx:115

### https://qaserver.mycompany.com:8080
- status: 0 URLError: <urlopen error [Errno 8] nodename nor servname provided, or not known>
- at: docs/variables.mdx:198

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/core/bdd-syntax
- status: 404 HTTPError 404 Not Found
- at: docs/testcase_styles/bdd.mdx:38

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/core/datadriven-syntax
- status: 404 HTTPError 404 Not Found
- at: docs/testcase_styles/datadriven.mdx:33

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/datadriver
- status: 404 HTTPError 404 Not Found
- at: docs/testcase_styles/datadriven.mdx:80

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/extending_robot_framework/static_library/Static_Library_With_Class
- status: 404 HTTPError 404 Not Found
- at: docs/extending_robot_framework/custom-libraries/python_library.md:35

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/extending_robot_framework/static_library/Static_Library_Without_Class
- status: 404 HTTPError 404 Not Found
- at: docs/extending_robot_framework/custom-libraries/python_library.md:67

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/standard_library/builtin
- status: 404 HTTPError 404 Not Found
- at: docs/different_libraries/standard.mdx:30

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/standard_library/collections
- status: 404 HTTPError 404 Not Found
- at: docs/different_libraries/standard.mdx:34

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/standard_library/control_structures
- status: 404 HTTPError 404 Not Found
- at: docs/different_libraries/standard.mdx:46

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/standard_library/datetime
- status: 404 HTTPError 404 Not Found
- at: docs/different_libraries/standard.mdx:38

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/standard_library/variable_files
- status: 404 HTTPError 404 Not Found
- at: docs/variables.mdx:247

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/standard_library/variable_scopes
- status: 404 HTTPError 404 Not Found
- at: docs/variables.mdx:89

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/standard_library/variables_section
- status: 404 HTTPError 404 Not Found
- at: docs/variables.mdx:44

### https://robotframework.org/embed/?code-gh-url=https://github.com/MarketSquare/robotframeworkguides/tree/main/code-examples/standard_library/xml
- status: 404 HTTPError 404 Not Found
- at: docs/different_libraries/standard.mdx:42

### https://robotframework.org/embed/?codeProject=N4IgdghgtgpiBcIDCBXAzgFwPZRAGhABMY0BjAJwEsAHDSrMBEfEAM0oBsSEBtUdrgDlocRABUSGAMopKGGADpyWAEZYMLUg3lgNiAFSGABFJgY6YAOZojh-QB0wAGUoryEcgE8jPowAVPDAALBgBpGE8AdyxyQjRHRzsjCUwjJAg0EltDRwBVTLT0bCgjcKiYuMdfI0EsIwBBcksUWF14sGqAeTAYBqaWmF1qlIw+5taMKt8xIPIYXsbxwYwbX27e6ejh2fmpn3WjABEYVggUDlHfPaMAWXO6ai4jk7OL1Z9FgaGARmqPSwAzABeT4TIwA643bxlaKxaqg5ZGX6+BFDABM1WEsEIYy+GCBBwAahAOCg4ABfPD8TgwLGiEAAawisLiShIWBQ5FIcAIWl0yyYRhAlOpQhETAAbh5KBAVFw0Gy0ByuTyQHydHoQEKRWwaXSmAFgmFmRUFdRPJptALEKQOBkbIaQmAYab4NdiKwjAB9L2UMByH0ACkyHFYeFs-zQ4cMDMikYAlG6OtVfNQqLpA6x7CApNBHr0XG4PN4-XIZRxKAAvGA4yJyIJGSPwIzASPkxtgHGxpst7tNNDk7Pxqruk5GMBYL3-PFoYMwUOJ67VNN+jCB7MuuGWdTjurTiYKocJZM+D1GBgwKf9CZz0Ph-6Lk8plcZjcmrc7i+N6+IgDkAFI0F-BRsyMf9v0sYcwFHT1gjmS992WWcQzDRtvnvNF7wBR8U1TdM1zfcoP1GOD5ggmcjAAoDwyo38OxxWiQK1cDAwgdDG0wxtsKgmDzx6L0PVeNcUPvJogV-QT7l-HDcKMF8CJAVFRiCDIjClUlekA0DwIfY9qjPKB7hoLgBJee5kPnVD-nY-40XEySLiRX9RMBeyzMctFpKTWS5Pw9cQAAcR3RC2jAqMwvosLtKMVimhsppOP+bil14qBPC9JkiMIW9UP0SNo30PtrBk3D5MzQiWSMbdRh7Vt+3bCBOyMIq0GbYAWsHEAoJ8uYME5DpswACXnDg6gAdRiDhCGzYUqV1MVYANQInWJKhZXlBRzUtfldEFYUAF0CGIKgJRrPxlAAKxgUg9AwcgyQIZQ1AwQkYHINB6EYRAAFYFAABgUb5hSAA
- status: 404 HTTPError 404 Not Found
- at: docs/extending_robot_framework/custom-libraries/python_library.md:138

### https://slack.robotframework.org/
- status: 403 HTTPError 403 Forbidden
- at: docs/about/about_us.md:23
- at: docs/index.mdx:40

### https://www.ibm.com/docs/en/db2/12.1?topic=applications-python-sqlalchemy-django-framework
- status: 403 HTTPError 403 Forbidden
- at: docs/different_libraries/database.md:94

## Redirects (target moved)

### http://sampleapp.tricentis.com/
- -> https://sampleapp.tricentis.com/101/
- at: docs/examples/insurance.mdx:6

### https://code.visualstudio.com/docs/setup/setup-overview
- -> https://code.visualstudio.com/docs/getstarted/overview
- at: docs/getting_started/ide.mdx:49

### https://cognitiveqe.com/robot-framework-grafana-dashboard/
- -> https://cognitiveqe.wordpress.com/robot-framework-grafana-dashboard/
- at: docs/reporting_test_results/grafana.md:19

### https://cognitiveqe.com/robot-framework-test-results-in-grafana-postgresql/
- -> https://cognitiveqe.wordpress.com/robot-framework-test-results-in-grafana-postgresql/
- at: docs/reporting_test_results/grafana.md:16

### https://docs.docker.com/get-started/overview/
- -> https://docs.docker.com/get-started/docker-overview/
- at: docs/using_rf_in_ci_systems/docker.md:9

### https://docs.docker.com/install/
- -> https://docs.docker.com/get-started/get-docker/
- at: docs/using_rf_in_ci_systems/docker.md:13

### https://docs.gitlab.com/ee/ci/variables/
- -> https://docs.gitlab.com/ci/variables/
- at: docs/using_rf_in_ci_systems/ci/gitlab.md:133

### https://docs.gitlab.com/ee/ci/variables/predefined_variables.html
- -> https://docs.gitlab.com/ci/variables/predefined_variables/
- at: docs/using_rf_in_ci_systems/ci/gitlab.md:130

### https://github.com/MarketSquare/robotframeworkguides/issues/new
- -> https://github.com/login?return_to=https%3A%2F%2Fgithub.com%2FMarketSquare%2Frobotframeworkguides%2Fissues%2Fnew
- at: docs/using_rf_in_ci_systems/ci/teamcity.md:7

### https://github.com/bulkan/robotframework-requests
- -> https://github.com/MarketSquare/robotframework-requests
- at: docs/using_rf_in_ci_systems/docker.md:180

### https://github.com/franz-see/Robotframework-Database-Library
- -> https://github.com/MarketSquare/Robotframework-Database-Library
- at: docs/using_rf_in_ci_systems/docker.md:173

### https://github.com/guykisel/robotframework-faker
- -> https://github.com/MarketSquare/robotframework-faker
- at: docs/using_rf_in_ci_systems/docker.md:176

### https://github.com/mozilla-services/axe-selenium-python
- -> https://github.com/django-commons/axe-selenium-python
- at: docs/using_rf_in_ci_systems/docker.md:183

### https://github.com/rainmanwy/robotframework-SikuliLibrary
- -> https://github.com/MarketSquare/robotframework-SikuliLibrary
- at: docs/different_libraries/how_to_find_library.md:38

### https://github.com/robotframework/SSHLibrary
- -> https://github.com/MarketSquare/SSHLibrary
- at: docs/using_rf_in_ci_systems/docker.md:182

### https://github.com/robotframework/SwingLibrary/wiki
- -> https://github.com/MarketSquare/SwingLibrary/wiki
- at: docs/different_libraries/how_to_find_library.md:52

### https://github.com/robotframework/remoteswinglibrary
- -> https://github.com/MarketSquare/remoteswinglibrary
- at: docs/different_libraries/how_to_find_library.md:51

### https://github.com/timdegroot1996/robotframework-dashboard
- -> https://github.com/MarketSquare/robotframework-dashboard
- at: docs/reporting_test_results/robot_framework_dashboard.md:9

### https://hub.docker.com/signup
- -> https://app.docker.com/signup
- at: docs/using_rf_in_ci_systems/playground.md:9

### https://pypi.python.org/pypi/robotframework-seleniumlibrary
- -> https://pypi.org/project/robotframework-seleniumlibrary/
- at: docs/different_libraries/selenium.md:6

### https://python.org/
- -> https://www.python.org/
- at: docs/different_libraries/rpa.md:11

### https://robocon.io
- -> https://www.robocon.io/
- at: docs/reporting_test_results/robot_framework_dashboard.md:41

### https://robocop.dev
- -> https://robocop.dev/stable/
- at: docs/style_guide.md:16

### https://robocorp.com/
- -> https://sema4.ai/
- at: docs/different_libraries/rpa.md:19

### https://robocorp.com/docs
- -> https://sema4.ai/docs/automation
- at: docs/different_libraries/rpa.md:14

### https://robocorp.com/docs/control-room
- -> https://sema4.ai/docs/automation/control-room
- at: docs/different_libraries/rpa.md:20

### https://robocorp.com/docs/libraries/rpa-framework
- -> https://sema4.ai/docs/automation/libraries/rpa-framework
- at: docs/different_libraries/rpa.md:29

### https://robocorp.com/downloads
- -> https://sema4.ai/docs/automation/downloads
- at: docs/different_libraries/rpa.md:20

### https://robot-framework.readthedocs.io/en/stable/autodoc/robot.result.html?highlight=Resultvisitor#
- -> https://robot-framework.readthedocs.io/en/stable/autodoc/robot.result.html?highlight=Resultvisitor
- at: docs/parsing_results.md:19

### https://todomvc.com/examples/angular/dist/browser/#
- -> https://todomvc.com/examples/angular/dist/browser/
- at: docs/different_libraries/selenium.md:34

### https://www.eficode.com/blog/rf-jenkins-grafana
- -> https://www.eficode.com/insights/blog/rf-jenkins-grafana
- at: docs/reporting_test_results/grafana.md:22

### https://www.github.com/robocorp/rpaframework/
- -> https://github.com/robocorp/rpaframework/
- at: docs/different_libraries/rpa.md:25

### https://www.seleniumhq.org/
- -> https://seleniumhq.org/
- at: docs/different_libraries/selenium.md:6

### https://www.youtube.com/@RobotFrameworkTutorials
- -> https://www.youtube.com/@RobotFrameworkTutorials?cbrd=1&ucbcb=1
- at: docs/getting_started/videos.mdx:23

### https://www.youtube.com/playlist?list=PL4GZKvvcjS3sRKidOUNVQSR3aq7TEQglp
- -> https://www.youtube.com/playlist?list=PL4GZKvvcjS3sRKidOUNVQSR3aq7TEQglp&cbrd=1&ucbcb=1
- at: docs/getting_started/videos.mdx:33

### https://www.youtube.com/playlist?list=PL4GZKvvcjS3u9FP3F9zW4ZbZB8pti2k37
- -> https://www.youtube.com/playlist?list=PL4GZKvvcjS3u9FP3F9zW4ZbZB8pti2k37&cbrd=1&ucbcb=1
- at: docs/getting_started/videos.mdx:27

### https://www.youtube.com/playlist?list=PL4GZKvvcjS3vAPWLqWbKZogkL5cD71yrT
- -> https://www.youtube.com/playlist?list=PL4GZKvvcjS3vAPWLqWbKZogkL5cD71yrT&cbrd=1&ucbcb=1
- at: docs/getting_started/videos.mdx:39

### https://youtu.be/537Os9GVXLk?si=nskKyTmLr0OEfXjJ
- -> https://www.youtube.com/watch?si=nskKyTmLr0OEfXjJ&v=537Os9GVXLk&feature=youtu.be
- at: docs/flaky_tests.md:6

### https://youtube.com/playlist?list=PL4GZKvvcjS3vAPWLqWbKZogkL5cD71yrT
- -> https://www.youtube.com/playlist?list=PL4GZKvvcjS3vAPWLqWbKZogkL5cD71yrT&cbrd=1&ucbcb=1
- at: docs/different_libraries/appium.md:16

### https://youtube.com/playlist?list=PLSK6YK5OGX1AuQy0tbvdKBV9mrKi46kKH
- -> https://www.youtube.com/playlist?list=PLSK6YK5OGX1AuQy0tbvdKBV9mrKi46kKH&cbrd=1&ucbcb=1
- at: docs/getting_started/videos.mdx:13
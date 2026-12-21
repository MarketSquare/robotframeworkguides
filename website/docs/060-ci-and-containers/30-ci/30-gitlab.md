---
title: GitLab CI/CD
description: How to run a Robot Framework suite in a GitLab CI/CD pipeline, using stages, jobs, a Docker image, artifacts, and variables.
tags: [ci, gitlab, docker]
content_type: how-to
status: current
applicable_versions: "pins the marketsquare/robotframework-browser:20.4.0 image"
---

# GitLab

This page is for Robot Framework users who want to run their suite automatically in GitLab CI/CD. It explains the parts of a `.gitlab-ci.yml` file — stages, jobs, the Docker image, scripts, artifacts, and variables — using a working Robot Framework example.

:::note[Before you start]
This page assumes you have a Robot Framework suite that runs locally. See [Install](/docs/start-here/install).
:::

GitLab is a development platform that provides a Git repository manager providing wiki, issue-tracking and continuous integration and deployment pipeline features, using an open-source license, developed by GitLab Inc.

To set up a CI Pipeline which will run your (test) jobs on a GitLab Runner, you need to create a `.gitlab-ci.yml` file in the root of your repository. This file contains the configuration of your CI Pipeline.

A CI Pipeline is a set of `jobs` that are executed in a specific order.  
`Stages` are used to group `jobs` together and to define the order in which they are executed.

## Example

An example for a CI Pipeline using a Dockerimage which runs Robot Framework jobs:

``` yaml title=".gitlab-ci.yml"
stages:
  - smoke
  - regression

image: marketsquare/robotframework-browser:20.4.0

run-smoke-tests:
  stage: smoke
  script:
    - robot --outputdir reports --xunit xunit.xml tests/smoke
  artifacts:
    when: always
    paths:
      - reports
    reports:
      junit: reports/xunit.xml

run-regression-tests:
    stage: regression
    script:
        - robot --outputdir reports --xunit xunit.xml tests/regression
    artifacts:
        when: always
        paths:
            - reports
        reports:
            junit: reports/xunit.xml
```

## Stages

``` yaml title=".gitlab-ci.yml"
stages:
  - smoke
  - regression
``` 

The Pipeline has two stages: `smoke` and `regression`.  
The `smoke` stage will be executed first, followed by the `regression` stage.  
Each stage can contain multiple jobs which will be executed in parallel (within the same stage).

## Jobs

``` yaml title=".gitlab-ci.yml"
run-smoke-tests:
  stage: smoke
  ...

run-regression-tests:
  stage: regression
  ...
```

The job `run-smoke-tests` is part of the `smoke` stage.  
The job `run-regression-tests` is part of the `regression` stage.  

Each job can contain multiple `scripts` which will be executed in sequence.  
The scripts are executed in the (Docker)`image` specified in the configuration.

## Image

``` yaml title=".gitlab-ci.yml"
image: marketsquare/robotframework-browser:20.4.0
```

The image is used to run the jobs in the CI Pipeline. It is possible to use a different image for each job. The `image` specified at the top of the configuration is used as the default image for all jobs (unless a job-specific image is specified).  
The default image used here is `marketsquare/robotframework-browser`, pinned to version `20.4.0`.

:::tip[Always pin the image tag]
Writing `image: marketsquare/robotframework-browser` without a tag means `:latest`, which moves across **major** versions — it rolled from 19.x to 20.0.0 on 7 June 2026. Your pipeline would then pick up a breaking change without a single commit in your repository. Pin the tag you tested with and raise it deliberately. See [Docker Images for Robot Framework](/docs/ci-and-containers/docker) for the available tags.
:::

## Scripts

``` yaml title=".gitlab-ci.yml"
script:
  - robot --outputdir reports tests/smoke
```

The `script` is a list of commands that will be executed in sequence for the job.  
The `script` specified here will run the Robot Framework tests in the `tests/smoke` folder and will output the results in the `reports` folder.  
It is possible to use multiple `script` commands in a job.

For example:

``` yaml title=".gitlab-ci.yml"
script:
  - pip install -r requirements.txt
  - mkdir reports
  - robot --outputdir reports tests/smoke
```

## Artifacts

``` yaml title=".gitlab-ci.yml"
artifacts:
  when: always
  paths:
    - reports
  reports:
    junit: reports/xunit.xml
```

The `artifacts` section is used to specify the files and folders that should be stored as artifacts after the job has finished.  
For example, you can store the test results (like the `log.html` and `report.html` files) as artifacts.  
Here, the `reports` folder is stored as an artifact. It contains all the test results and screenshots.  
That's possible, because the `--outputdir` in the `robot` command was set to `reports`.

``` bash
robot --outputdir reports --xunit xunit.xml tests/smoke
```  

:::caution[`when: always` is not the default]
GitLab's default is `artifacts:when: on_success` — artifacts are uploaded *only when the job succeeds*. For a test job that is exactly backwards: a failing run is the one where you need `log.html`, `report.html` and the failure screenshots, and it is precisely the run that would upload nothing. `robot` exits non-zero as soon as one test fails, so without `when: always` the reports above are silently dropped on every red pipeline. The allowed values are `on_success` (default), `on_failure` and `always`.
:::

`artifacts:reports:junit` is a separate, additional mechanism: it makes GitLab parse the file and show per-test results in the pipeline's **Tests** tab and in merge request widgets, instead of only offering a ZIP to download. Robot Framework writes a suitable file with `--xunit`; the path is relative to `--outputdir`, so `--outputdir reports --xunit xunit.xml` produces `reports/xunit.xml`.

## Variables

``` yaml title=".gitlab-ci.yml"
variables:
  ROBOT_OPTIONS: "--variable BROWSER:chrome"

run-smoke-tests:
    stage: smoke
    script:
        - robot --outputdir reports --xunit xunit.xml $ROBOT_OPTIONS tests/smoke
    artifacts:
        when: always
        paths:
        - reports
        reports:
            junit: reports/xunit.xml
``` 

It is possible to define variables in the configuration, either at the top of the file or in a job.  
Also [predefined GitLab variables](https://docs.gitlab.com/ee/ci/variables/predefined_variables.html) or variables defined for your project settings can be used.  
Especially for handling secrets, it is recommended to use `CI Variables` in your project settings.  

Check out the [GitLab CI Variables](https://docs.gitlab.com/ee/ci/variables/) documentation for more information.  

## Next steps

- For the full `.gitlab-ci.yml` reference, see the [GitLab CI/CD documentation](https://docs.gitlab.com/ee/ci/).
- Comparing options? See [GitHub Actions](/docs/ci-and-containers/ci/github-actions), [Jenkins](/docs/ci-and-containers/ci/jenkins), and [Azure DevOps](/docs/ci-and-containers/ci/azure-devops), or browse all [CI Systems](/docs/ci-and-containers/ci).
- For more about the `marketsquare/robotframework-browser` image used above, see [Docker Images for Robot Framework](/docs/ci-and-containers/docker).

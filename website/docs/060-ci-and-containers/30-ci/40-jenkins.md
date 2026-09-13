---
title: Jenkins
description: How to run a Robot Framework suite from a Jenkinsfile, publish results with the Robot Framework plugin, and set up the Browser library behind a firewall.
tags: [ci, jenkins]
content_type: how-to
status: current
applicable_versions: version-independent
---

# Jenkins

This page is for Robot Framework users who want to run their suite from a Jenkins pipeline. It covers writing a Jenkinsfile that runs `robot`, publishing results with the Robot Framework plugin, and preparing a Jenkins agent to run the Browser library behind a firewall.

:::note[Before you start]
This page assumes you have a Robot Framework suite that runs locally. See [Install](/docs/start-here/install).
:::

Jenkins is an open source automation server, which allows you to integrate into
multiple different tools and platforms with various plugins.

In order to run **jobs**, you need a **Jenkinsfile** written in Groovy. Each Jenkinsfile has some
**stages**, which contain one or more **steps**. Each job is run on some **node**
(or **agent**), which contains all the necessary software to run your job.

If you want to run Robot Framework in your Jenkins job, you need to have `robotframework` installed
on the executing node. If you then want to publish your results, so that they are viewable
in Jenkins, use the [Robot Framework plugin](https://plugins.jenkins.io/robot/). To get the most
out of the plugin, please refer to the official plugin documentation.

By default, Jenkins won't allow you to open log files in the Jenkins UI. To allow this, you need
to [change your CSP settings](https://plugins.jenkins.io/robot/#plugin-content-log-file-not-showing-properly).
However, please note that **changing your CSP settings will potentially expose your Jenkins instance
to security vulnerabilities.**

## Examples

### Jenkinsfile with a stage **Run Robot**

```groovy
pipeline {
    agent { label "robot" } // run on an agent, which has Robot Framework installed

    stages {
        stage("Run Robot") {
            steps {
                // --nostatusrc prevents your job from failing automatically if any
                // tests fail. This is then later handled with the RF plugin with
                // pass thresholds
                sh script: "robot --nostatusrc my_tests.robot", returnStatus: true
            }
        }
    }

    post {
        always {
            robot outputPath: '.', passThreshold: 80.0, unstableThreshold: 70.0
        }
    }
}
```

### Jenkinsfile with parameters and multiple stages

:::note[Declarative syntax]
A `pipeline { }` block may only contain sections, directives, steps and assignment statements, so build parameters belong in the `parameters` directive — not in a `properties([parameters([...])])` step — and a bare `def` cannot sit at pipeline level either. See the [Jenkins Pipeline syntax reference](https://www.jenkins.io/doc/book/pipeline/syntax/#declarative-pipeline). Values that have to survive from one stage to the next go into `environment` (or `env`), because a variable declared inside a `script` block is gone when that stage ends.
:::

```groovy
pipeline {
    agent { label 'robot' } // how is your Jenkins agent labeled, so that right kind of agent is used for execution

    parameters {
        choice(name: 'ENVIRONMENT', choices: ['test', 'staging'], description: 'Environment to run the tests against')
        string(name: 'INCLUDE', defaultValue: 'valid_loginORinvalid_login', description: 'Specify which tags you want to run (e.g. valid_login)')
        string(name: 'EXCLUDE', defaultValue: '', description: 'Specify if you want to exclude tests by category tags')
        string(name: 'FOLDER', defaultValue: 'tests', description: 'Specify the folder for tests (e.g. . for current dir)')
        string(name: 'BRANCH', defaultValue: 'main', description: 'Specify the branch for tests (e.g. main)')
    }

    environment {
        // Filled in by the "Define args" stage below and read again in "Run Robot tests".
        ROBOT_ARGS = ''
    }

    stages {
        stage('Checkout') {
            steps {
                script {
                    // checkout your code here, e.g. the branch in params.BRANCH
                }
            }
        }
        stage('Define args') {
            steps {
                script {
                    def args = ''
                    if (params.INCLUDE) {
                        args += " -i ${params.INCLUDE}"
                    }
                    if (params.EXCLUDE) {
                        args += " -e ${params.EXCLUDE}"
                    }
                    if (params.FOLDER) {
                        args += " ${params.FOLDER}"
                    } else {
                        args += ' .'
                    }
                    env.ROBOT_ARGS = args
                }
            }
        }
        stage('Run Robot tests') {
            steps {
                sh """
                    robot -d test_results ${env.ROBOT_ARGS}   # etc.
                """
            }
            post {
                always {
                    // Note! Careful not to mix the Jenkins `robot` step with the `robot` command run inside the previous
                    // `sh` step! The `robot` step _only_ publishes the results for Jenkins and the `robot` command
                    // inside `sh` step runs the tests!
                    robot(
                        outputPath          : 'test_results',
                        outputFileName      : "output.xml",
                        reportFileName      : 'report.html',
                        logFileName         : 'log.html',
                        disableArchiveOutput: false,
                        passThreshold       : 95.0,
                        unstableThreshold   : 95.0,
                        otherFiles          : "**/*.png",
                    )
                }
            }
        }
        // Other stages...
    }
}
```

## Special notes about running tests with Browser library behind firewall

This is related especially to the use of Browser library which requires installations and initialisation to be done before the tests can be executed.

### Preparing the Jenkins agent

These are steps that need to be done by the person administrating the Jenkins agents.

1. Install all the tools that are needed for running the tests: nodejs, python 3.x, Robot Framework, Browser library
1. Set `PLAYWRIGHT_BROWSERS_PATH` to point where you want to install browsers
1. Execute `rfbrowser init` to get the base setup for Browser library. Note that you still need to execute it with Jenkins user as well, see below.

### Preparing the Jenkins configuration file

These are steps you need to have in your Jenkins configuration. I recommend putting those as commands in the same shell command set together with test execution ("command to run your tests")

1. `npm config set registry https://local-site-for-node-modules` \<-- here you need a server that is providing all required node modules; if it doesn't exist proxy config might work as well
1. Additional commands that might be needed could be `npm config set strict-ssl false` or `npm config set always-auth true` depending how the server is configured
1. Then run `rfbrowser init --skip-browsers` to avoid the installation of browsers that may appear hard over the firewall
1. ... and use instead the ones installed by root when the agent was initialised by pointing with `PLAYWRIGHT_BROWSERS_PATH` to the location defined

Now you should be ready to execute tests.

## Next steps

- For plugin configuration and CSP settings, see the [Robot Framework plugin documentation](https://plugins.jenkins.io/robot/).
- Comparing options? See [GitHub Actions](/docs/ci-and-containers/ci/github-actions), [GitLab](/docs/ci-and-containers/ci/gitlab), and [Azure DevOps](/docs/ci-and-containers/ci/azure-devops), or browse all [CI Systems](/docs/ci-and-containers/ci).
- To run tests in a container instead of installing dependencies on the agent, see [Docker Images for Robot Framework](/docs/ci-and-containers/docker).

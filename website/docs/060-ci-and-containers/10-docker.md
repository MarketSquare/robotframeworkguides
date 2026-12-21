---
sidebar_label: Docker Images
title: Docker Images for Robot Framework
description: How to build a Docker image that runs a Robot Framework suite, and which ready-made community images to use instead of building your own.
tags: [docker, containers]
content_type: how-to
status: current
applicable_versions: "the Browser Library example builds FROM mcr.microsoft.com/playwright:v1.62.1-noble, matching the Playwright version bundled with robotframework-browser 20.4.0; the pull examples pin marketsquare/robotframework-browser:20.4.0"
---

This page is for Robot Framework users who want to run their test suite inside a Docker container, so it behaves the same on a laptop, a colleague's machine, or a CI runner. It covers installing Docker, building your own Robot Framework image, and a couple of popular pre-built images you can pull instead.

:::note[Before you start]
This page assumes you have a Robot Framework suite that runs locally. See [Install](/docs/start-here/install).
:::

## Docker

Check out the [official Docker Documentation](https://docs.docker.com/get-started/overview/) for more information about Docker.

### Installation

If you want to build Dockerimages and run containers on your local machine, you need to install Docker. You can find the installation instructions for your operating system on the [Docker website](https://docs.docker.com/install/).

#### Docker Desktop

Docker Desktop is an easy-to-install application for your Mac or Windows environment that enables you to start coding and containerizing in minutes. Docker Desktop includes everything you need to build, run, and share containerized applications directly from your machine. 

However, while Docker itself is open source, Docker Desktop is not. Docker Desktop is a **commercial product** 💰 developed by Docker, Inc. that includes additional features and functionality beyond the open source Docker Engine.  

:::note
Commercial use of Docker Desktop in larger enterprises (more than 250 employees OR more than $10 million USD in annual revenue) and in government entities requires a **paid subscription**.
:::

#### Alternatives to Docker Desktop

##### Linux
You can install Docker on your Linux machine without using Docker Desktop.
Please find more information on the [here](https://docs.docker.com/engine/install/).

Make sure you follow the instructions for the `Server` installation.  
For example the installation instructions for [Ubuntu](https://docs.docker.com/engine/install/ubuntu/)

##### Windows

You can install Docker on your Windows machine also **without using Docker Desktop**. 

For that, you need to   
- Set up a virtual machine using the WSL 2 (Windows Subsystem for Linux)
- Install Docker Engine in the WSL 2 VM (following the instructions for Linux)

You can find more information in the guide [How To Install Docker Without Docker Desktop On Windows](https://www.paulsblog.dev/how-to-install-docker-without-docker-desktop-on-windows/).

The [guide](https://www.paulsblog.dev/how-to-install-docker-without-docker-desktop-on-windows/) will explain how to
- Enable the WSL 2 feature on Windows
- Install a Linux distribution from the Microsoft Store
- Install Docker Engine in the WSL 2 VM
- Configure Docker to start on boot
- Install Docker Compose
- Integrate Docker commands into your PowerShell 

## Creating a Robot Framework Dockerimage

You can choose from a lot of different base images to build your own Docker image.  
One possibility is to use one of the official [python](https://hub.docker.com/_/python) images.  

As they already contain `python` and `pip`, you can install `robotframework` and other libraries using pip easily.  
There are different tags for different python versions and operating systems.

``` Dockerfile title="Dockerfile"
FROM python:3
RUN pip install robotframework
```

### Examples

To **build** the examples below, you can use the following command:

``` bash
docker build -t my-robotframework-dockerimage .
```	

When you **run** the container, it makes sense to mount the folder containing your tests into the container.  
You can do that using the `-v` option.
Let's assume the folder is located at `/home/user/my-project/` on your local machine.  

``` bash	title="Folder structure"
my-project/
├── Dockerfile
├── tests/
│   └── testsuite.robot
└── results/
```

The following command will run the container and mount the folders `my-project/` into the container.  
The tests in the folder `my-project/tests` will be executed and the results will be written into the folder `my-project/results`.

That way, you can easily run your tests in a container and have the results on your local machine.

``` bash
docker run -it --rm -v /home/user/my-project:/my-project my-robotframework-dockerimage bash -c "robot --outputdir /my-project/results /my-project/tests"
```


#### Simple Python Dockerimage with Robot Framework

A very simple python image, which only adds robotframework  

``` Dockerfile title="Dockerfile"
FROM python:3
RUN pip install robotframework
```

You can also add your python dependencies into a file `requirements.txt` and then install them using `pip install -r requirements.txt`.

```bash title="Folder structure"
.
├── Dockerfile
└── requirements.txt
```

```txt title="requirements.txt"
robotframework
robotframework-requests
robotframework-datadriver
```

``` Dockerfile title="Dockerfile"
FROM python:3

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt
```

#### Dockerimage with Robot Framework and Browser Library

An image containing robotframework and robotframework-browser.  
It is based on `playwright` baseimage, as it contains necessary dependencies like nodejs and npm.

:::caution[Pin a base image tag that matches your Browser Library]
Earlier versions of this page used the unversioned `mcr.microsoft.com/playwright:focal` tag. That tag still resolves, but Microsoft has not rebuilt it since 16 August 2024 and Ubuntu 20.04 (focal) has left standard support, so its Playwright, Python and browser versions are frozen — focal only ships Python 3.8, which caps `robotframework-browser` at 18.8.1.

Pick a current versioned tag from the [Playwright Docker documentation](https://playwright.dev/docs/docker) instead, and match it to the Playwright version your Browser Library release bundles: `robotframework-browser` ships a pinned Playwright in its Node wrapper, and `rfbrowser init` installs the browsers for exactly that version. Version 20.4.0 bundles Playwright 1.62.1, hence `v1.62.1-noble` below. The base image bakes its browsers into `PLAYWRIGHT_BROWSERS_PATH=/ms-playwright`, and `rfbrowser init` installs into the same directory: when the versions match it finds them already there, and when they drift apart it downloads a second set alongside — bloating the image, and only the second set is the one Browser Library actually drives.
:::

``` Dockerfile title="Dockerfile"
FROM mcr.microsoft.com/playwright:v1.62.1-noble
USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3-venv \
 && rm -rf /var/lib/apt/lists/*
USER pwuser
# Ubuntu 24.04 (noble) marks its system Python as externally managed (PEP 668),
# so `pip install --user` is refused. Install into a virtualenv instead.
RUN python3 -m venv /home/pwuser/venv
ENV PATH="/home/pwuser/venv/bin:${PATH}"
RUN pip install --no-cache-dir robotframework robotframework-browser==20.4.0
RUN rfbrowser init
ENV NODE_PATH=/usr/lib/node_modules
```


## Popular Docker Images for Robot Framework

### marketsquare/robotframework-browser

https://github.com/MarketSquare/robotframework-browser/tree/main/docker

``` bash
docker pull marketsquare/robotframework-browser:20.4.0
```

The image comes with robotframework-browser and robotframework, and with pre-initialized browsers and other dependencies for running headful tests in the container.

:::tip[Pin the tag]
Upstream documents this image as `docker pull marketsquare/robotframework-browser`, which means `:latest`. That is a moving target across **major** versions — the tag rolled from 19.x to 20.0.0 on 7 June 2026 — so a pipeline that was green yesterday can break today without anyone touching the repository. Pin the tag you tested with (`:20.4.0` at the time of writing) and raise it deliberately; the [tag list on Docker Hub](https://hub.docker.com/r/marketsquare/robotframework-browser/tags) shows what is available.
:::

Example usage:
``` bash
# The seccomp profile is not part of the image — download it first.
wget https://raw.githubusercontent.com/microsoft/playwright/main/utils/docker/seccomp_profile.json

docker run --rm -v $(pwd)/atest/test/:/test --ipc=host --user pwuser --security-opt seccomp=seccomp_profile.json marketsquare/robotframework-browser:20.4.0 bash -c "robot --outputdir /test/output /test"
```

`docker run -v` is used to mount the directory containing tests on the supervising machine. In this example robot output will also be output inside the test directory

The `--ipc=host` and `--security-opt seccomp=seccomp_profile.json` flags are what upstream recommends for best Chrome compatibility. `seccomp_profile.json` is a file **you** provide: without the `wget` above, `docker run` aborts with `no such file or directory` before the container starts. If you do not need Chrome, you can leave both flags off.

### ppodgorsek/robot-framework

https://github.com/ppodgorsek/docker-robot-framework


<details>
  <summary>Check the list of included packages</summary>
  <p>The image contains Robot Framework and a huge collection of helpful libraries. The list below reflects the upstream image at the time of writing (Robot Framework 7.3.2 on <code>fedora:42</code>); the versions change with every release, so treat the <a href="https://github.com/ppodgorsek/docker-robot-framework#what-is-it">upstream README</a> as the authoritative list.</p>
  <ul>
    <li><a href="https://github.com/robotframework/robotframework">Robot Framework</a></li>
    <li><a href="https://github.com/MarketSquare/robotframework-browser">Robot Framework Browser Library</a></li>
    <li><a href="https://github.com/franz-see/Robotframework-Database-Library">Robot Framework DatabaseLibrary</a></li>
    <li><a href="https://github.com/Snooz82/robotframework-datadriver">Robot Framework Datadriver</a></li>
    <li><a href="https://github.com/testautomation/DateTimeTZ">Robot Framework DateTimeTZ</a></li>
    <li><a href="https://github.com/guykisel/robotframework-faker">Robot Framework Faker</a></li>
    <li><a href="https://github.com/kowalpy/Robot-Framework-FTP-Library">Robot Framework FTPLibrary</a></li>
    <li><a href="https://pypi.org/project/robotframework-imaplibrary2/">Robot Framework IMAPLibrary 2</a></li>
    <li><a href="https://github.com/mkorpela/pabot">Robot Framework Pabot</a></li>
    <li><a href="https://github.com/bulkan/robotframework-requests">Robot Framework Requests</a></li>
    <li><a href="https://github.com/robotframework/SeleniumLibrary">Robot Framework SeleniumLibrary</a></li>
    <li><a href="https://github.com/robotframework/SSHLibrary">Robot Framework SSHLibrary</a></li>
    <li><a href="https://github.com/mozilla-services/axe-selenium-python">Axe Selenium Library</a></li>
    <li>Firefox</li>
    <li><a href="https://googlechromelabs.github.io/chrome-for-testing/">Chrome for Testing</a> (plus the Chromium and Firefox builds that <code>rfbrowser init</code> installs for the Browser library)</li>
    <li>Microsoft Edge (amd64 only — Edge is not available for Linux on ARM)</li>
    <li><a href="https://pypi.org/project/awscli/">Amazon AWS CLI</a></li>
  </ul>
</details>


This container can be run using the following command:

``` bash
    docker run \
        -v <local path to the reports' folder>:/opt/robotframework/reports:Z \
        -v <local path to the test suites' folder>:/opt/robotframework/tests:Z \
        ppodgorsek/robot-framework:<version>
```

## Next steps

- Use one of these images from a pipeline: [GitLab CI](/docs/ci-and-containers/ci/gitlab) runs jobs directly in a Docker image, while [GitHub Actions](/docs/ci-and-containers/ci/github-actions), [Jenkins](/docs/ci-and-containers/ci/jenkins), and [Azure DevOps](/docs/ci-and-containers/ci/azure-devops) install Robot Framework on the runner instead. Browse all [CI Systems](/docs/ci-and-containers/ci) guides.
- For the full Dockerfile syntax and CLI reference, see the [official Docker documentation](https://docs.docker.com/reference/).
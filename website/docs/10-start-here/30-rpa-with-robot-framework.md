---

sidebar_label: RPA with Robot Framework
title: RPA with Robot Framework
description: What changes when you use Robot Framework for RPA instead of testing — isolation, pinned dependencies, and where to find RPA libraries.
tags: [rpa, getting-started]
content_type: explanation
status: current
applicable_versions: version-independent
---

This page is for people who found Robot Framework while looking for RPA rather than testing. Most of the documentation on this site is written with test automation in mind, and almost all of it applies to you unchanged — the same syntax, the same libraries, the same editors. What follows explains the handful of places where RPA genuinely differs, and points you at the RPA-specific resources.

:::note[Before you start]
This page assumes Robot Framework is installed. The installation steps are the same for RPA as for testing — see [Install](/docs/start-here/install).
:::

## About Robotic Process Automation (RPA)

Robotic Process Automation (RPA) is similar to test automation on the technical level, but the mentality is different on the business and results side. In RPA, it is pretty standard that you are not running on a machine you control entirely, so your robot needs to be "self-sufficient" and isolated. Also, instead of finding and documenting places where robot execution fails or succeeds, the aim is always to succeed and get the result of the process. 

Isolation and repeatability are the other vital points in RPA. The bot needs to execute with minimal setup by IT people, and where governance is a thing, locking down your dependencies is a must-have feature.
Use a reproducible environment for your bots: a virtual environment created from a fully pinned lock file (for example with `pip`, `uv`, `Poetry` or `conda`), or a container image. In RPA, you do not want loose dependency handling breaking your production bots.

> Remember `pip install numpy` does **not** mean you will get the latest version;<br/>
it means you are OK with getting whatever version you get :wink:

All this validates a separate getting started brief and a difference in tooling. The actual logic of calling out APIs and interacting with browsers and applications is still the same as in test automation. 

:rocket: So by this point, you should have run your first bot, have an editor / IDE up and running, and have an idea of the slight differences between RPA and test automation using Robot Framework.
You are raring to go, so go ahead and check out the resources and libraries part.

## RPA resources to get started

For the resources and libraries part you can check out the following pages:
* [RPA libraries](/docs/libraries/rpa-framework)
* [How to find the right library](/docs/libraries/how-to-choose)

The main point to remember is that with Robot Framework and Python, there are just about no limits to what you can do. There are a ton of libraries out there, but you can also make your own.

We always recommend giving back to the open-source community, as you usually get more back than you put in. 

For example:
It is quite rare that the business value of an RPA process is in the library that interacts with an application or an API, so why not publish the connectivity part as open-source and get others to chip in on the maintenance and improvements? This way, you can focus more on the actual RPA problem.
* [Releasing your own library](/docs/extending/custom-libraries/releasing_your_own_libraries)
* [Help out with this documentation](/docs/about/contribute)
* Create example bots into the public repository and ping in the forums and Slacks

## Editors and IDEs

What you build is ordinary Robot Framework and Python code, so the same editor
setup applies whether you are automating tests or processes.

:point_right: **[Set up your IDE](/docs/start-here/editors)** covers Visual Studio Code
and PyCharm, the RobotCode extension for both, and how to configure running and
debugging from the editor.

## Where to go next

- [Writing your first code](/docs/start-here/your-first-suite) — the Robot Framework syntax; write `*** Tasks ***` instead of `*** Test Cases ***` and everything else is identical.
- [RPA libraries](/docs/libraries/rpa-framework) — the RPA Framework library set for files, Excel, email, browsers and desktop apps.
- [Running Robot Framework in containers](/docs/ci-and-containers/docker) — one way to get the isolated, reproducible environment described above.
- [Robot Framework User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html) — the authoritative reference, including RPA-specific options such as `--rpa`.
